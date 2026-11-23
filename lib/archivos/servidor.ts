import 'server-only'
import { createHash } from 'node:crypto'
import type { SupabaseClient } from '@supabase/supabase-js'

export async function recuperarArchivoPrivado(form: FormData, supabase: SupabaseClient, bucket: string, prefijo: string): Promise<File | null> {
  const ruta = form.get('archivoRuta'), sha = form.get('archivoSha256')
  if (typeof ruta !== 'string' || typeof sha !== 'string' || !/^[0-9a-f]{64}$/.test(sha) || !ruta.startsWith(prefijo)) return null
  const sufijo = ruta.slice(prefijo.length)
  const tipos: Record<string, string> = { png: 'image/png', jpg: 'image/jpeg', webp: 'image/webp', pdf: 'application/pdf' }
  const ext = sufijo.split('.').pop() ?? ''
  const esperado = bucket === 'comprobantes-pago' ? `${sha}.${ext}` : ext
  if (!tipos[ext] || sufijo !== esperado || (bucket !== 'comprobantes-pago' && ext === 'pdf')) return null
  const { data, error } = await supabase.storage.from(bucket).download(ruta)
  if (error || !data || !data.size || data.size > 5242880) return null
  const bytes = Buffer.from(await data.arrayBuffer())
  if (createHash('sha256').update(bytes).digest('hex') !== sha) return null
  return new File([bytes], `archivo.${ext}`, { type: tipos[ext] })
}
