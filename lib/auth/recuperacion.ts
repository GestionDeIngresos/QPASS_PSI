import type { Session, SupabaseClient } from '@supabase/supabase-js'

const CLAVE = 'qpass:recuperacion'
type Contexto = { usuario: string; vence: number }
let contextoEnMemoria: Contexto | null = null
const observados = new WeakSet<SupabaseClient>()
const enlacesEnProceso = new WeakMap<SupabaseClient, { firma: string; resultado: Promise<boolean> }>()

export async function aceptarRecuperacionImplicita(cliente: SupabaseClient, url: URL): Promise<boolean | null> {
  const hash = new URLSearchParams(url.hash.slice(1))
  if (hash.get('type') !== 'recovery') return null
  const access_token = hash.get('access_token')
  const refresh_token = hash.get('refresh_token')
  if (!access_token || !refresh_token) return false
  const anterior = enlacesEnProceso.get(cliente)
  // React StrictMode puede montar dos veces el efecto: validar una sola vez.
  if (anterior?.firma === url.hash) return anterior.resultado
  const resultado = (async () => {
    const { data, error } = await cliente.auth.setSession({ access_token, refresh_token })
    if (error || !data.session) return false
    const { data: verificada, error: errorUsuario } = await cliente.auth.getUser()
    if (errorUsuario || verificada.user?.id !== data.session.user.id) return false
    guardarRecuperacion(data.session)
    return true
  })().finally(() => {
    // Eliminar credenciales de la URL también si fueron rechazadas. Se mantienen
    // solo en la sesión gestionada por Supabase; nunca en el contexto de interfaz.
    if (window.location.hash === url.hash) {
      const limpia = new URL(window.location.href)
      limpia.hash = ''
      window.history.replaceState(window.history.state, '', limpia.toString())
    }
  })
  enlacesEnProceso.set(cliente, { firma: url.hash, resultado })
  return resultado
}

// Solo contexto de interfaz por pestaña: nunca guardar tokens o contraseñas aquí.
export function guardarRecuperacion(sesion: Session) {
  contextoEnMemoria = {
    usuario: sesion.user.id,
    vence: Math.min((sesion.expires_at ?? 0) * 1000, Date.now() + 15 * 60 * 1000),
  }
  try { sessionStorage.setItem(CLAVE, JSON.stringify(contextoEnMemoria)) } catch { /* Puede continuar sin almacenamiento. */ }
}

export function leerRecuperacion(): Contexto | null {
  try {
    const valor: unknown = JSON.parse(sessionStorage.getItem(CLAVE) ?? 'null')
    if (valor && typeof valor === 'object' && 'usuario' in valor && 'vence' in valor &&
      typeof valor.usuario === 'string' && typeof valor.vence === 'number') {
      return { usuario: valor.usuario, vence: valor.vence }
    }
  } catch { /* Usar el contexto de esta instancia si el almacenamiento está bloqueado. */ }
  return contextoEnMemoria
}

export function borrarRecuperacion() {
  contextoEnMemoria = null
  try { sessionStorage.removeItem(CLAVE) } catch { /* Almacenamiento deshabilitado. */ }
}

export function observarRecuperacion(cliente: SupabaseClient) {
  if (typeof window === 'undefined' || observados.has(cliente)) return
  observados.add(cliente)
  // Suscribirse al crear el cliente, antes de que la inicialización asíncrona
  // consuma el código y notifique PASSWORD_RECOVERY. No depende del montaje React.
  cliente.auth.onAuthStateChange((evento, sesion) => {
    if (evento === 'PASSWORD_RECOVERY' && sesion) guardarRecuperacion(sesion)
    if (evento === 'SIGNED_OUT') borrarRecuperacion()
  })
}
