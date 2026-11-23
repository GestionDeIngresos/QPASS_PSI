import 'server-only'
import { redirect } from 'next/navigation'
import { obtenerSesionActual } from './sesion'
import { rutaInicioRol } from './roles'

export async function exigirCliente() {
  const sesion = await obtenerSesionActual()
  if (!sesion || sesion.perfil?.activo !== true) redirect('/login')
  if (sesion.perfil.rol !== 'cliente') redirect(rutaInicioRol(sesion.perfil.rol))
  return sesion
}
