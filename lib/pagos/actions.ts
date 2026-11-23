'use server'

import { revalidatePath } from 'next/cache'
import { obtenerSesionActual } from '@/lib/auth/sesion'
import { createAdminClient } from '@/lib/supabase/admin'
import type { CompraInput } from '@/lib/compras/types'
import type { PagoEntrada, RespuestaPago } from './types'
import { leerComprobante } from './lectura'
import { validarTextoComprobante } from './comprobante'
import { qrVigente } from './config'

const uuid = (v: unknown): v is string => typeof v === 'string' && /^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(v)
const fallo = (error: string, campo?: 'correo'): RespuestaPago => ({ ok: false, error, campo })
const autorizado = async () => {
  const s = await obtenerSesionActual()
  return s?.perfil?.activo === true && s.perfil.rol === 'cliente' ? s : null
}
function errorRpc(e: { message: string; code?: string }): RespuestaPago {
  const mensajes: Record<string, string> = {
    SOLO_CLIENTE: 'Solo una cuenta cliente activa puede comprar entradas.',
    SIN_CUPO: 'Ya no queda suficiente cupo. Reduce la cantidad o elige otro tipo de entrada.',
    LIMITE_EXCEDIDO: 'Superas el límite de entradas por persona. Cuenta también las compras que tienes pendientes.',
    EVENTO_NO_DISPONIBLE: 'El evento ya no está disponible para la venta.',
    QR_VENCIDO: 'El QR bancario venció. No realices ningún pago; contacta al administrador.',
    SOLICITUD_REUTILIZADA: 'La solicitud pertenece a otra selección. Actualiza la página.',
    RESERVA_VENCIDA: 'La reserva venció. Si ya pagaste, conserva el comprobante y contacta al administrador. No vuelvas a pagar.',
    COMPROBANTE_REUTILIZADO: 'Este comprobante u operación ya se utilizó en otra compra.',
    DEMASIADAS_RESERVAS: 'Tienes tres reservas pendientes. Termina una o cancélala antes de continuar.',
    PAGO_NO_VALIDO: 'No se encontró la reserva de tu compra.',
  }
  if (['CORREO_INVALIDO', 'DESTINATARIO_NO_VALIDO', 'DESTINATARIO_ES_COMPRADOR'].includes(e.message)) return fallo(
    e.message === 'DESTINATARIO_ES_COMPRADOR' ? 'Ese es tu correo. Desactiva «Para otra persona».' : 'El destinatario debe tener una cuenta cliente registrada y activa.', 'correo')
  if (e.code === 'PGRST202' || e.code === '42883') return fallo('El pago por QR todavía no está habilitado en la base de datos. No realices ningún pago; contacta al administrador.')
  if (e.code === '23505') return fallo(mensajes.COMPROBANTE_REUTILIZADO)
  return fallo(mensajes[e.message.trim()] ?? 'No pudimos completar la operación. Reintenta con los mismos datos.')
}

export async function prepararCompra(input: CompraInput): Promise<RespuestaPago> {
  try {
    const s = await autorizado()
    if (!s) return fallo('Inicia sesión con una cuenta cliente activa para comprar.')
    if (!process.env.SUPABASE_SERVICE_ROLE_KEY) return fallo('El pago por QR no está configurado en el servidor. No realices ningún pago; contacta al administrador.')
    if (!uuid(input?.solicitudId) || !/^[1-9][0-9]{0,8}$/.test(input?.eventoId ?? '') || !Array.isArray(input?.lineas)
      || input.lineas.length < 1 || input.lineas.length > 10 || input.lineas.some(l => !/^[1-9][0-9]{0,8}$/.test(l?.tipoTicketId ?? '') || !Number.isInteger(l.cantidad) || l.cantidad < 1 || l.cantidad > 10)
      || new Set(input.lineas.map(l => l.tipoTicketId)).size !== input.lineas.length) return fallo('La selección de entradas no es válida.')
    const correo = input.correoDestino === null ? null : typeof input.correoDestino === 'string' ? input.correoDestino.trim().toLowerCase() : ''
    if (correo !== null && (!correo || correo.length > 254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(correo))) return fallo('Ingresa un correo válido.', 'correo')
    const { data, error } = await s.supabase.rpc('preparar_pago_entrada_qr', {
      p_solicitud: input.solicitudId, p_evento: input.eventoId, p_correo: correo,
      p_lineas: input.lineas.map(l => ({ tipo_ticket_id: l.tipoTicketId, cantidad: l.cantidad })),
    })
    if (error) return errorRpc(error)
    return { ok: true, pago: data as PagoEntrada }
  } catch { return fallo('No pudimos conectar. Reintenta con la misma selección para recuperar tu reserva.') }
}

export async function cancelarCompra(pagoId: string): Promise<{ ok: boolean; error?: string }> {
  try {
    const s = await autorizado()
    if (!s || !uuid(pagoId)) return { ok: false, error: 'No tienes permiso para cancelar esta reserva.' }
    const { data, error } = await s.supabase.rpc('cancelar_pago_entrada_qr', { p_pago: pagoId })
    if (error || data !== true) return { ok: false, error: 'No se pudo cancelar. Revisa si tu compra ya fue confirmada antes de continuar.' }
    return { ok: true }
  } catch { return { ok: false, error: 'No se pudo conectar. Vuelve a intentar cancelar esta misma reserva.' } }
}

export async function confirmarCompra(form: FormData): Promise<RespuestaPago> {
  try {
    const s = await autorizado()
    const id = form.get('pagoId')
    if (!s || !uuid(id)) return fallo('Inicia sesión con una cuenta cliente activa y selecciona tu compra.')
    const { data, error } = await s.supabase.rpc('consultar_pago_entrada_qr', { p_pago: id })
    if (error) return errorRpc(error)
    const pago = data as PagoEntrada | null
    if (!pago) return fallo('No encontramos una reserva de tu cuenta.')
    if (pago.estado === 'confirmado') return { ok: true, pago }
    if (pago.estado !== 'pendiente' || Date.parse(pago.venceEn) <= Date.now()) return errorRpc({ message: 'RESERVA_VENCIDA' })
    if (Number(pago.total) > 0 && !qrVigente()) return errorRpc({ message: 'QR_VENCIDO' })
    let sha: string | null = null, ruta: string | null = null, referencia: string | null = null
    const admin = createAdminClient()
    if (Number(pago.total) > 0) {
      let archivo = form.get('comprobante')
      if (!(archivo instanceof File) && form.get('archivoRuta')) {
        const { recuperarArchivoPrivado } = await import('@/lib/archivos/servidor')
        archivo = await recuperarArchivoPrivado(form, s.supabase, 'comprobantes-pago', `${s.user.id}/${id}/`)
      }
      if (!(archivo instanceof File)) return fallo('Adjunta el comprobante del banco como imagen o PDF.')
      const lectura = await leerComprobante(archivo)
      const validacion = validarTextoComprobante(lectura.texto, Number(pago.total))
      if (!validacion.ok) return validacion
      sha = lectura.sha256; referencia = validacion.referencia
      ruta = `${s.user.id}/${id}/${sha}.${lectura.extension}`
      if (form.get('archivoRuta') && form.get('archivoRuta') !== ruta) return fallo('El formato del comprobante no coincide con el archivo adjunto.')
      const { error: subir } = form.get('archivoRuta') ? { error: null } : await admin.storage.from('comprobantes-pago').upload(ruta, lectura.bytes, { contentType: lectura.mime, upsert: false })
      if (subir && !('statusCode' in subir && String(subir.statusCode) === '409')) return fallo('No pudimos guardar el comprobante. Conserva el archivo y vuelve a enviarlo; no vuelvas a pagar.')
    }
    const { data: confirmado, error: confirmar } = await admin.rpc('confirmar_pago_entrada_qr', {
      p_pago: id, p_comprador: s.user.id, p_sha256: sha, p_ruta: ruta, p_referencia: referencia,
    })
    if (confirmar) return errorRpc(confirmar)
    for (const ruta of ['/eventos', '/mis-compras', '/compra']) revalidatePath(ruta, 'layout')
    return { ok: true, pago: confirmado as PagoEntrada }
  } catch (e) {
    if (e instanceof Error && /^(Adjunta|Usa |Hay otros|No pudimos leer)/.test(e.message)) return fallo(e.message)
    return fallo('No se conoce el resultado. Reenvía el mismo comprobante para recuperar tu compra. No vuelvas a pagar.')
  }
}
