'use client'

import { prepararCargaPrivada } from './actions'
import { createClient } from '@/lib/supabase/client'
import type { DestinoArchivo } from './types'

/** El archivo viaja a Storage privado; la Server Action recibe solo su referencia. */
export async function enviarArchivoPrivado(form: FormData, archivo: File, contexto: { destino: DestinoArchivo; solicitud: string; eventoId?: number }): Promise<FormData> {
  if (!archivo.size || archivo.size > 5242880) throw new Error('Selecciona un archivo de hasta 5 MB.')
  const digest = await crypto.subtle.digest('SHA-256', await archivo.arrayBuffer())
  const sha256 = Array.from(new Uint8Array(digest), b => b.toString(16).padStart(2, '0')).join('')
  const permiso = await prepararCargaPrivada({ ...contexto, tamano: archivo.size, tipo: archivo.type, sha256 })
  if (!permiso.ok) throw new Error(permiso.error)
  if (permiso.token) {
    const { error } = await createClient().storage.from(permiso.bucket).uploadToSignedUrl(permiso.ruta, permiso.token, archivo, { contentType: archivo.type })
    // Si la respuesta se perdió, el servidor puede recuperar el objeto por hash.
    if (error && !('statusCode' in error && String(error.statusCode) === '409')) throw new Error('No se pudo completar la carga del archivo. Conserva el mismo archivo y reintenta.')
  }
  const pequeno = new FormData()
  for (const [clave, valor] of form.entries()) if (!(valor instanceof File)) pequeno.append(clave, valor)
  pequeno.set('archivoRuta', permiso.ruta)
  pequeno.set('archivoSha256', sha256)
  return pequeno
}
