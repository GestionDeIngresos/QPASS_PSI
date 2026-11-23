/** Rutas comunes al navegador y al servidor; el rol procede de usuarios, nunca de user_metadata. */
export function rutaInicioRol(rol: string | null | undefined): string {
  const rutas: Record<string, string> = {
    cliente: '/eventos', admin: '/admin', organizador: '/organizador',
    supervisor: '/supervisor', recargador: '/recargador', devolucion: '/devolucion',
    negocio: '/negocio', ayudante: '/ayudante',
  }
  return rutas[rol ?? ''] ?? '/mi-cuenta/perfil'
}

export function destinoTrasLogin(rol: string | null | undefined, next: string | null): string {
  const inicio = rutaInicioRol(rol)
  if (!next || !next.startsWith('/') || next.startsWith('//') || /[\\\u0000-\u001f]/.test(next)) return inicio
  const ruta = next.split(/[?#]/)[0]
  if (rol === 'cliente') {
    return ['eventos', 'compra', 'mis-compras', 'mi-cuenta'].some(p => ruta === `/${p}` || ruta.startsWith(`/${p}/`)) ? next : inicio
  }
  return ruta === inicio || ruta.startsWith(`${inicio}/`) || ruta === '/mi-cuenta/perfil' ? next : inicio
}
