'use server'

import { obtenerSesionActual } from '@/lib/auth/sesion'
import type { ResultadoPropietarioQr } from '@/lib/organizador/propietario-qr'

export async function consultarPropietarioQr(evento: number, codigo: string): Promise<ResultadoPropietarioQr> {
  if (!Number.isSafeInteger(evento) || evento < 1 || evento > 2147483647 || typeof codigo !== 'string' || !codigo.trim() || codigo.length > 255)
    return { ok: false, error: 'Selecciona uno de tus eventos e ingresa un QR válido.' }
  try {
    const s = await obtenerSesionActual()
    if (!s || s.perfil?.activo !== true || s.perfil.rol !== 'organizador')
      return { ok: false, error: 'Debes iniciar sesión con una cuenta organizador activa.' }
    // La RPC verifica de nuevo el rol y organizador_id; no se usa una clave administrativa.
    const { data, error } = await s.supabase.rpc('consultar_propietario_qr_organizador', { p_evento: evento, p_codigo: codigo.trim() })
    if (error) return { ok: false, error: error.code === '42501' ? 'Solo puedes consultar QR de tus propios eventos.'
      : ['PGRST202', '42883'].includes(error.code) ? 'La consulta de propietarios aún no está habilitada en la base de datos. Contacta al administrador.'
      : 'No se pudo consultar el QR. Inténtalo de nuevo.' }
    if (data === null) return { ok: true, propietario: null }
    if (!data || typeof data.nombreCompleto !== 'string' || typeof data.correo !== 'string' || typeof data.evento !== 'string'
      || !['digital', 'fisico'].includes(data.origen) || typeof data.estadoEntrada !== 'string')
      return { ok: false, error: 'No se pudo verificar la información del propietario.' }
    return { ok: true, propietario: {
      nombreCompleto: data.nombreCompleto, correo: data.correo, evento: data.evento,
      origen: data.origen, estadoEntrada: data.estadoEntrada,
    } }
  } catch { return { ok: false, error: 'No se pudo conectar. Vuelve a consultar el mismo QR.' } }
}
