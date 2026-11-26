import { NextResponse, type NextRequest } from 'next/server'
import { createServerClient } from '@supabase/ssr'
import { rutaInicioRol } from '@/lib/auth/roles'

// Rutas que exigen sesión (por prefijo). /admin y /organizador ya quedan cubiertas para el Sprint 2.
const RUTAS_PROTEGIDAS = ['/eventos', '/compra', '/mis-compras', '/admin', '/organizador', '/supervisor', '/ayudante', '/mi-cuenta', '/negocio', '/devolucion', '/recargador']
// Pantallas de acceso: con sesión iniciada no tiene sentido mostrarlas.
const RUTAS_SOLO_INVITADOS = ['/login', '/register']

const coincide = (ruta: string, base: string) => ruta === base || ruta.startsWith(base + '/')

export async function middleware(request: NextRequest) {
  // Next.js extrae este nonce del encabezado de petición para sus scripts.
  // Las vistas usan sesión/cookies y se renderizan dinámicamente.
  const nonce = btoa(crypto.randomUUID())
  const origen = new URL(process.env.NEXT_PUBLIC_SUPABASE_URL!).origin
  const desarrollo = process.env.NODE_ENV === 'development'
  const csp = [
    "default-src 'self'",
    `script-src 'self' 'nonce-${nonce}' 'strict-dynamic'${desarrollo ? " 'unsafe-eval'" : ''}`,
    "style-src 'self' 'unsafe-inline'",
    "img-src 'self' data: blob: https:",
    "font-src 'self' data:",
    `connect-src 'self' ${origen} ${origen.replace(/^http/, 'ws')}${desarrollo ? ' ws: http://localhost:*' : ''}`,
    "media-src 'self' blob: data:",
    "worker-src 'self' blob:",
    "object-src 'none'",
    "frame-src 'none'",
    "base-uri 'self'",
    "form-action 'self'",
    "frame-ancestors 'none'",
    ...(!desarrollo && request.nextUrl.protocol === 'https:' ? ['upgrade-insecure-requests'] : []),
  ].join('; ')
  const continuar = () => {
    const headers = new Headers(request.headers)
    headers.set('x-nonce', nonce)
    headers.set('Content-Security-Policy', csp)
    const response = NextResponse.next({ request: { headers } })
    response.headers.set('Content-Security-Policy', csp)
    return response
  }
  let supabaseResponse = continuar()

  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() {
          return request.cookies.getAll()
        },
        setAll(cookiesToSet) {
          cookiesToSet.forEach(({ name, value }) => request.cookies.set(name, value))
          supabaseResponse = continuar()
          cookiesToSet.forEach(({ name, value, options }) =>
            supabaseResponse.cookies.set(name, value, options)
          )
        },
      },
    }
  )

  // Verifica la firma del JWT (JWKS local cuando el proyecto lo soporta).
  // Los guards y las acciones siguen leyendo usuario/permisos actuales.
  const { data, error } = await supabase.auth.getClaims()
  const autenticado = !error && Boolean(data?.claims?.sub)

  const { pathname, search } = request.nextUrl
  // Las Server Actions deben devolver su protocolo RSC, no un POST redirigido
  // a HTML de login. Cada acción valida la sesión y sus permisos en servidor.
  const esServerAction = request.method === 'POST' && request.headers.has('next-action')

  // Redirige conservando las cookies de sesión que Supabase pudo haber refrescado
  const redirigir = (destino: string, next?: string) => {
    const url = request.nextUrl.clone()
    url.pathname = destino
    url.search = ''
    if (next) url.searchParams.set('next', next)
    const respuesta = NextResponse.redirect(url)
    respuesta.headers.set('Content-Security-Policy', csp)
    respuesta.headers.set('Cache-Control', 'private, no-store')
    supabaseResponse.cookies.getAll().forEach((c) => respuesta.cookies.set(c))
    return respuesta
  }

  if (!autenticado && !esServerAction && RUTAS_PROTEGIDAS.some((base) => coincide(pathname, base))) {
    return redirigir('/login', pathname + search)
  }
  if (autenticado && RUTAS_SOLO_INVITADOS.some((base) => coincide(pathname, base))) {
    // Un JWT firmado puede seguir vigente después de revocar su sesión.
    // Usar la misma comprobación que los layouts antes de sacar al usuario
    // de /login evita el ciclo /login -> panel -> /login.
    const { data: usuarioActual, error: errorUsuario } = await supabase.auth.getUser()
    if (!errorUsuario && usuarioActual.user) {
      const { data: perfil } = await supabase.from('usuarios').select('rol, activo').eq('id', usuarioActual.user.id).maybeSingle()
      if (perfil?.activo === true) return redirigir(rutaInicioRol(perfil.rol))
    }
  }

  return supabaseResponse
}

export const config = {
  matcher: ['/((?!_next/static|_next/image|favicon.ico|.*\\.(?:svg|png|jpg|jpeg|gif|webp)$).*)'],
}
