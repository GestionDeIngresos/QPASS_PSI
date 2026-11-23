'use server'

import { createHash } from 'node:crypto'
import { obtenerSesionActual } from '@/lib/auth/sesion'
import { createAdminClient } from '@/lib/supabase/admin'
import type { CargaArchivo, PermisoCarga } from './types'

export async function prepararCargaPrivada(input: CargaArchivo): Promise<PermisoCarga> {
  const fallo = (error: string): PermisoCarga => ({ ok: false, error })
  try {
    const s = await obtenerSesionActual()
    if (!s?.perfil?.activo) return fallo('Inicia sesión con una cuenta activa para adjuntar archivos.')
    if (!input || !['pago', 'acceso', 'devolucion'].includes(input.destino) || !/^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(input.solicitud)
      || !/^[0-9a-f]{64}$/.test(input.sha256) || !Number.isSafeInteger(input.tamano) || input.tamano < 1 || input.tamano > 5242880)
      return fallo('Selecciona un archivo válido de hasta 5 MB.')
    const tipos: Record<string, string> = { 'image/png': 'png', 'image/jpeg': 'jpg', 'image/webp': 'webp', 'application/pdf': 'pdf' }
    const ext = tipos[input.tipo]
    if (!ext || (input.destino !== 'pago' && ext === 'pdf')) return fallo('El formato del archivo no está permitido.')
    let bucket: string, ruta: string
    if (input.destino === 'pago') {
      if (s.perfil.rol !== 'cliente') return fallo('Solo una cuenta cliente puede adjuntar comprobantes de compra.')
      const { data, error } = await s.supabase.rpc('consultar_pago_entrada_qr', { p_pago: input.solicitud })
      if (error || !data || data.estado !== 'pendiente' || Date.parse(data.venceEn) <= Date.now() || Number(data.total) <= 0)
        return fallo('La reserva no está disponible para recibir un comprobante. Revisa tu compra antes de pagar otra vez.')
      bucket = 'comprobantes-pago'; ruta = `${s.user.id}/${input.solicitud}/${input.sha256}.${ext}`
    } else {
      const rol = input.destino === 'acceso' ? 'supervisor' : 'cliente'
      if (s.perfil.rol !== rol && !(input.destino === 'acceso' && s.perfil.rol === 'admin')) return fallo('Tu cuenta no puede adjuntar ese archivo.')
      if (!Number.isSafeInteger(input.eventoId) || input.eventoId! < 1 || input.eventoId! > 2147483647) return fallo('Selecciona un evento válido.')
      // El cliente autenticado firma con RLS: la política de Storage verifica también evento y carpeta.
      bucket = input.destino === 'acceso' ? 'accesos' : 'devoluciones'
      ruta = `${s.user.id}/${input.eventoId}/${input.solicitud}.${ext}`
    }
    const storage = (input.destino === 'pago' ? createAdminClient() : s.supabase).storage.from(bucket)
    const { data, error } = await storage.createSignedUploadUrl(ruta, { upsert: false })
    if (!error && data?.token) return { ok: true, bucket, ruta, token: data.token }
    // Un reintento puede encontrar el objeto inmutable ya recibido.
    const { data: anterior } = await storage.download(ruta)
    if (anterior && anterior.size === input.tamano && createHash('sha256').update(Buffer.from(await anterior.arrayBuffer())).digest('hex') === input.sha256)
      return { ok: true, bucket, ruta, token: null }
    return fallo('No se pudo preparar la carga privada. Revisa tus permisos y vuelve a intentarlo.')
  } catch { return fallo('No se pudo conectar para adjuntar el archivo. Vuelve a intentarlo.') }
}
