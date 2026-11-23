import 'server-only'
import { createRequire } from 'node:module'
import { createHash } from 'node:crypto'
import path from 'node:path'
import sharp from 'sharp'
import { createWorker, type Worker } from 'tesseract.js'
import { MAX_COMPROBANTE } from './config'

const requireLocal = createRequire(path.join(process.cwd(), 'package.json'))
let lecturasActivas = 0

async function reconocer(imagen: Buffer): Promise<string> {
  const datos = requireLocal('@tesseract.js-data/spa') as { langPath: string }
  let worker: Worker | undefined
  let vencido = false
  let temporizador: ReturnType<typeof setTimeout> | undefined
  const trabajo = (async () => {
    worker = await createWorker('spa', 1, { langPath: datos.langPath, cacheMethod: 'none', gzip: true,
      workerPath: requireLocal.resolve('tesseract.js/src/worker-script/node/index.js'),
      errorHandler: () => { /* La promesa del trabajo propaga el error, sin imprimir comprobantes. */ },
    })
    if (vencido) { await worker.terminate(); throw new Error('LECTURA_AGOTADA') }
    return (await worker.recognize(imagen)).data.text
  })()
  try {
    return await Promise.race([trabajo, new Promise<never>((_, reject) => {
      temporizador = setTimeout(() => { vencido = true; reject(new Error('LECTURA_AGOTADA')) }, 45000)
    })])
  } finally {
    clearTimeout(temporizador)
    if (worker) await worker.terminate().catch(() => {})
  }
}

export async function leerComprobante(archivo: File) {
  if (archivo.size <= 0 || archivo.size > MAX_COMPROBANTE) throw new Error('Adjunta una imagen o PDF de hasta 5 MB.')
  if (lecturasActivas >= 2) throw new Error('Hay otros comprobantes en revisión. Espera unos segundos y vuelve a enviar el mismo archivo.')
  lecturasActivas++
  let etapa = 'archivo'
  try {
    const bytes = Buffer.from(await archivo.arrayBuffer())
    const pdf = bytes.subarray(0, 5).toString('ascii') === '%PDF-'
    let texto = '', extension: string, mime: string
    if (pdf) {
      extension = 'pdf'; mime = 'application/pdf'
      etapa = 'pdf-importar'
      const pdfjs = await import('pdfjs-dist/legacy/build/pdf.mjs')
      etapa = 'pdf-abrir'
      const tarea = pdfjs.getDocument({ data: new Uint8Array(bytes),
        useSystemFonts: true, maxImageSize: 12000000, disableFontFace: true,
        standardFontDataUrl: path.dirname(requireLocal.resolve('pdfjs-dist/package.json')) + '/standard_fonts/',
        wasmUrl: path.dirname(requireLocal.resolve('pdfjs-dist/package.json')) + '/wasm/',
      })
      try {
        const doc = await tarea.promise
        if (doc.numPages > 3) throw new Error('Adjunta un comprobante de hasta 3 páginas.')
        for (let i = 1; i <= doc.numPages; i++) {
          const pagina = await doc.getPage(i)
          etapa = 'pdf-texto'
          const contenido = await pagina.getTextContent()
          const nativo = contenido.items.map(item => 'str' in item ? item.str + (item.hasEOL ? '\n' : ' ') : '').join('')
          const tieneDatos = /(?:MONTO|IMPORTE|TOTAL|\bBS\b|BOB)/i.test(nativo) && /(?:DESTINATARIO|DESTINO|BENEFICIARIO|PARA)/i.test(nativo)
          if (nativo.trim().length >= 35 && tieneDatos) texto += nativo + '\n'
          else {
            etapa = 'pdf-imagen'
            const { createCanvas } = await import('@napi-rs/canvas')
            const base = pagina.getViewport({ scale: 1 })
            const viewport = pagina.getViewport({ scale: Math.min(2, 2200 / Math.max(base.width, base.height)) })
            const canvas = createCanvas(Math.ceil(viewport.width), Math.ceil(viewport.height))
            await pagina.render({ canvas: canvas as unknown as HTMLCanvasElement, viewport }).promise
            texto += await reconocer(await canvas.encode('png')) + '\n'
          }
          pagina.cleanup()
        }
      } finally { await tarea.destroy() }
    } else {
      etapa = 'imagen-preparar'
      const imagen = sharp(bytes, { limitInputPixels: 12000000, failOn: 'warning' })
      const meta = await imagen.metadata()
      if (!['jpeg', 'png', 'webp'].includes(meta.format ?? '') || (meta.pages ?? 1) > 1) throw new Error('Usa una imagen JPG, PNG, WEBP o un PDF.')
      extension = meta.format === 'jpeg' ? 'jpg' : meta.format!
      mime = `image/${meta.format}`
      const preparada = await imagen.rotate().resize({ width: 1800, height: 2400, fit: 'inside', withoutEnlargement: false }).flatten({ background: '#fff' }).grayscale().normalize().png().toBuffer()
      etapa = 'imagen-ocr'
      texto = await reconocer(preparada)
    }
    return { texto, bytes, extension, mime, sha256: createHash('sha256').update(bytes).digest('hex') }
  } catch (e) {
    if (e instanceof Error && /^(Adjunta|Usa |Hay otros)/.test(e.message)) throw e
    // Solo diagnóstico técnico: nunca texto del documento, claves ni URLs de Storage.
    if (e instanceof Error) console.error('QPASS_LECTURA_ERROR', {
      etapa, nombre: e.name, codigo: 'code' in e ? String(e.code) : undefined,
      dependencia: /Cannot find (?:module|package) ['"]([^'"]+)/.exec(e.message)?.[1],
      worker: /worker/i.test(e.message), domMatrix: /DOMMatrix/.test(e.message),
      ubicacion: e.stack?.split('\n').filter(linea => /^\s+at /.test(linea)).slice(0, 3),
    })
    throw new Error('No pudimos leer el archivo. Usa el PDF original sin contraseña o una foto nítida del comprobante completo.')
  } finally { lecturasActivas-- }
}
