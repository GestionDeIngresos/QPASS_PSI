import Link from 'next/link'
import { redirect } from 'next/navigation'
import { obtenerSesionActual } from '@/lib/auth/sesion'
import { rutaInicioRol } from '@/lib/auth/roles'
import { IdentificarPropietarioQr } from '@/components/organizador/IdentificarPropietarioQr'

export const metadata = { title: 'Identificar propietario por QR · QPass' }

export default async function Page() {
  const s = await obtenerSesionActual()
  if (!s || s.perfil?.activo !== true) redirect('/login?next=/organizador/identificar-qr')
  if (s.perfil.rol !== 'organizador') redirect(rutaInicioRol(s.perfil.rol))
  const { data, error } = await s.supabase.from('eventos').select('id, titulo')
    .eq('organizador_id', s.user.id).order('fecha_evento', { ascending: false })
  if (error) throw new Error('No se pudieron cargar tus eventos. Inténtalo de nuevo.')
  return <div className="mx-auto w-full max-w-3xl space-y-6">
    <div><h1 className="text-3xl font-extrabold text-white">Identificar propietario por QR</h1>
      <p className="mt-3 text-sm text-muted">Escanea una entrada digital o una manilla vinculada para consultar a quién pertenece dentro de tus eventos.</p></div>
    {data?.length ? <IdentificarPropietarioQr eventos={data.map(e => ({ id: Number(e.id), titulo: e.titulo }))} />
      : <div className="rounded-2xl border border-border bg-card p-6"><p className="text-muted">Todavía no tienes eventos para consultar.</p><Link href="/organizador/eventos" className="mt-4 inline-block text-accent underline">Ir a Mis Eventos</Link></div>}
  </div>
}
