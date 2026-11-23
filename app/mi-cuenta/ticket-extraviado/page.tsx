import { exigirCuenta } from '@/lib/saldos/server'
import { TicketExtraviado } from '@/components/saldos/TicketExtraviado'
export const metadata = { title: 'Ticket extraviado · QPass' }
export default async function Page() {
  const { supabase, user, perfil } = await exigirCuenta()
  let consulta = supabase.from('eventos').select('id, titulo')
    .eq('estado', 'publicado').order('fecha_evento', { ascending: false })
  if (['supervisor', 'recargador', 'devolucion'].includes(perfil?.rol ?? '')) {
    const { data: asignaciones, error } = await supabase.from('asignaciones_staff')
      .select('evento_id').eq('usuario_id', user.id).eq('rol_staff', perfil!.rol)
    if (error) throw new Error('No se pudieron cargar tus eventos asignados.')
    consulta = consulta.in('id', (asignaciones ?? []).map(a => a.evento_id))
  }
  const { data: eventos, error } = await consulta
  if (error) throw new Error('No se pudieron cargar los eventos para la consulta.')
  return (
    <div className="mx-auto w-full max-w-3xl space-y-6 px-4 py-10">
      <h1 className="text-3xl font-extrabold">Ticket físico extraviado</h1>
      <TicketExtraviado eventos={eventos ?? []}/>
    </div>
  )
}
