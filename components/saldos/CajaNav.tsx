'use client'
import Link from 'next/link'
import { usePathname } from 'next/navigation'
import type { RolCaja } from '@/lib/saldos/types'
export function CajaNav({ rol, horizontal = false }: { rol: RolCaja; horizontal?: boolean }) {
  const ruta = usePathname()
  const enlaces = [
    {
      href: `/${rol}`,
      texto: rol === 'recargador' ? 'Nueva recarga' : 'Devolución presencial'
    },
    { href: `/${rol}/historial`, texto: 'Historial' },
    ...(rol === 'recargador'
      ? [{ href: '/recargador/reportes', texto: 'Mis reportes' }]
      : [{ href: '/devolucion/solicitudes', texto: 'Solicitudes virtuales' }]),
    { href: '/mi-cuenta/ticket-extraviado', texto: 'Ticket extraviado' }
  ]
  return (
    <nav
      aria-label={`Navegación ${rol}`}
      className={horizontal ? 'flex gap-2 overflow-x-auto px-4 py-3' : 'flex flex-col gap-2 px-4 py-4'}
    >
      {enlaces.map((e) => (
        <Link
          key={e.href}
          href={e.href}
          aria-current={ruta === e.href ? 'page' : undefined}
          className={`min-w-0 max-w-full whitespace-normal [overflow-wrap:anywhere] rounded-lg border px-4 py-2.5 text-sm font-semibold transition ${ruta === e.href ? 'border-pink bg-pink/10 text-white' : 'border-transparent text-muted hover:bg-white/5 hover:text-white'}`}
        >
          {e.texto}
        </Link>
      ))}
    </nav>
  )
}
