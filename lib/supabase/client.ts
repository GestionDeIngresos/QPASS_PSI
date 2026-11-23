import { createBrowserClient } from '@supabase/ssr'
import { createClient as createSupabaseClient } from '@supabase/supabase-js'
import { observarRecuperacion } from '@/lib/auth/recuperacion'

export function createClient() {
  const enlaceRecuperacion = typeof window !== 'undefined' &&
    new URLSearchParams(window.location.hash.slice(1)).get('type') === 'recovery'
  const cliente = createBrowserClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    // El formulario verifica explícitamente este enlace antes de habilitarse.
    enlaceRecuperacion ? { auth: { detectSessionInUrl: false } } : undefined
  )
  observarRecuperacion(cliente)
  return cliente
}

// Solo solicita el correo: no inicia sesión ni cambia el cliente PKCE de la app.
// Sin un verificador ligado al navegador de origen, el correo puede abrirse en
// Chrome aunque se haya solicitado desde la vista web de VS Code.
export function createPasswordRecoveryClient() {
  return createSupabaseClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    { auth: { flowType: 'implicit', persistSession: false, autoRefreshToken: false, detectSessionInUrl: false } }
  )
}
