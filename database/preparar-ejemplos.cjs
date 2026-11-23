/* eslint-disable @typescript-eslint/no-require-imports -- Herramienta de instalación para una réplica nueva. */
const fs = require('node:fs')
const path = require('node:path')
const { createClient } = require('@supabase/supabase-js')

async function main() {
  if (!process.argv[2]) throw new Error('Uso: node database/preparar-ejemplos.cjs ruta-al-env-de-la-replica')
  process.loadEnvFile(process.argv[2])
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL?.replace(/\/$/, '')
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY
  if (!url || !key) throw new Error('Faltan URL y clave secret de la réplica.')
  if (new URL(url).hostname === 'gnpqyrypallnloltwceu.supabase.co') throw new Error('No se permite cargar ejemplos sobre el proyecto publicado.')
  const db = createClient(url, key, { auth: { persistSession: false, autoRefreshToken: false } })
  const actual = await db.auth.admin.listUsers({ perPage: 1 })
  if (actual.error) throw actual.error
  if (actual.data.users.length) throw new Error('Auth debe estar vacío. No se reemplazan cuentas existentes.')
  for (const tabla of ['usuarios', 'eventos', 'compras', 'ventas']) {
    const r = await db.from(tabla).select('*', { count: 'exact', head: true })
    if (r.error) throw r.error
    if (r.count !== 0) throw new Error('La réplica debe estar vacía: ' + tabla)
  }
  const directorio = path.join(__dirname, '.local')
  fs.mkdirSync(directorio, { recursive: true })
  const manifest = JSON.parse(fs.readFileSync(path.join(__dirname, 'ejemplos/manifest.json')))
  const nombres = ['Andrés Gabriel Molina Rojas', 'Valeria Camila Rojas Méndez', 'Diego Fernando Arce Salinas', 'Lucía Fernanda Vargas Ríos', 'Gabriel Andrés Quispe Torres', 'Mariana Belén Vega Rojas', 'Sebastián Alejandro Mendoza Paz', 'Nicolás Daniel Flores Roca']
  const ids = {}
  // Dejar constancia local de cada cuenta creada si hay un fallo parcial.
  // No ejecutar de nuevo a ciegas; retirar únicamente estas cuentas en la réplica.
  for (const [i, rol] of Object.keys(manifest.usuarios).entries()) {
    const r = await db.auth.admin.createUser({ email: rol + '1@gmail.com', password: '12345678', email_confirm: true, user_metadata: { nombre: nombres[i], carnet_identidad: String(7316041 + i) } })
    if (r.error) throw r.error
    ids[rol] = r.data.user.id
    fs.writeFileSync(path.join(directorio, 'cuentas-creadas.json'), JSON.stringify(ids, null, 2))
  }
  const sustituir = texto => {
    for (const [rol, id] of Object.entries(ids)) texto = texto.replaceAll('__UUID_' + rol.toUpperCase() + '__', id)
    return texto.replaceAll('__SUPABASE_URL__', url)
  }
  for (const objeto of manifest.objetos) {
    const r = await db.storage.from(objeto.bucket).upload(sustituir(objeto.ruta), fs.readFileSync(path.join(__dirname, 'ejemplos', objeto.local)), { contentType: objeto.mime, upsert: false })
    if (r.error) throw r.error
  }
  const sql = sustituir(fs.readFileSync(path.join(__dirname, '02_datos_ejemplo.sql.template'), 'utf8'))
  if (/__UUID_|__SUPABASE_URL__/.test(sql)) throw new Error('Quedaron parámetros sin resolver.')
  fs.writeFileSync(path.join(directorio, '02_datos_ejemplo.sql'), sql)
  console.log('Ocho cuentas y 15 archivos preparados en la réplica. Ejecuta database/.local/02_datos_ejemplo.sql en su SQL Editor. No se ejecutó SQL automáticamente.')
}

main().catch(e => { console.error(e.message); process.exitCode = 1 })
