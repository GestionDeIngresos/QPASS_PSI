import 'server-only'
import { createHash } from 'node:crypto'
import sharp from 'sharp'
import { MAX_COMPROBANTE } from './config'

/** Comprueba el archivo adjunto, sin interpretar los datos del comprobante. */
export async function validarArchivoComprobante(archivo: File) {
  if (archivo.size <= 0 || archivo.size > MAX_COMPROBANTE) throw new Error('Adjunta una imagen o PDF de hasta 5 MB.')
  try {
    const bytes = Buffer.from(await archivo.arrayBuffer())
    let extension: string, mime: string
    if (bytes.subarray(0, 5).toString('ascii') === '%PDF-') {
      extension = 'pdf'; mime = 'application/pdf'
      const pdfjs = await import('pdfjs-dist/legacy/build/pdf.mjs')
      const tarea = pdfjs.getDocument({ data: new Uint8Array(bytes) })
      try {
        const doc = await tarea.promise
        if (doc.numPages > 3) throw new Error('Adjunta un comprobante de hasta 3 páginas.')
      } finally { await tarea.destroy() }
    } else {
      const imagen = sharp(bytes, { limitInputPixels: 12000000, failOn: 'warning' })
      const meta = await imagen.metadata()
      if (!['jpeg', 'png', 'webp'].includes(meta.format ?? '') || (meta.pages ?? 1) > 1) throw new Error('Usa una imagen JPG, PNG, WEBP o un PDF.')
      extension = meta.format === 'jpeg' ? 'jpg' : meta.format!
      mime = `image/${meta.format}`
      // Decodificar permite rechazar imágenes corruptas o archivos disfrazados.
      await imagen.stats()
    }
    return { bytes, extension, mime, sha256: createHash('sha256').update(bytes).digest('hex') }
  } catch (e) {
    if (e instanceof Error && /^(Adjunta|Usa )/.test(e.message)) throw e
    throw new Error('No pudimos abrir el archivo. Adjunta una imagen válida o un PDF sin contraseña.')
  }
}
