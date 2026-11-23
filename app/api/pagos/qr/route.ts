import { readFile } from 'node:fs/promises'
import path from 'node:path'
import { obtenerSesionActual } from '@/lib/auth/sesion'
import { qrVigente } from '@/lib/pagos/config'

export const runtime = 'nodejs'
export async function GET() {
  const sesion = await obtenerSesionActual()
  if (sesion?.perfil?.activo !== true || sesion.perfil.rol !== 'cliente') return new Response(null, { status: 403 })
  if (!qrVigente()) return new Response('El QR bancario venció.', { status: 410 })
  const bytes = await readFile(path.join(process.cwd(), 'assets/pagos/qr-bancario.jpeg'))
  return new Response(bytes, { headers: { 'Content-Type': 'image/jpeg', 'Cache-Control': 'private, no-store', 'X-Content-Type-Options': 'nosniff' } })
}
