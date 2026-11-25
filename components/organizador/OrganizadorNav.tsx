'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { MENU_ORGANIZADOR, type ItemMenuOrganizador } from '@/components/organizador/menu'

function Icono({ tipo }: { tipo: ItemMenuOrganizador['icono'] }) {
  const comun = {
    'aria-hidden': true,
    viewBox: '0 0 24 24',
    className: 'h-4 w-4 shrink-0',
    fill: 'none',
    stroke: 'currentColor',
    strokeWidth: 2,
    strokeLinecap: 'round' as const,
    strokeLinejoin: 'round' as const,
  }
  return tipo === 'qr' ? (
    <svg {...comun}><rect x="3" y="3" width="6" height="6" rx="1" /><rect x="15" y="3" width="6" height="6" rx="1" /><rect x="3" y="15" width="6" height="6" rx="1" /><path d="M15 15h3v3h3M15 21h3M21 12v3M12 3v3M3 12h6" /></svg>
  ) : tipo === 'calendario' ? (
    <svg {...comun}>
      <rect x="3" y="5" width="18" height="16" rx="2" />
      <path d="M16 3v4M8 3v4M3 11h18" />
    </svg>
  ) : (
    <svg {...comun}>
      <circle cx="12" cy="12" r="9" />
      <path d="M12 7v5l3 2" />
    </svg>
  )
}

/** Menú lateral (vertical) o barra de pestañas (horizontal, en móvil y tableta) */
export function OrganizadorNav({ horizontal = false }: { horizontal?: boolean }) {
  const ruta = usePathname()

  return (
    <nav className={horizontal ? 'flex gap-2 overflow-x-auto px-4 py-3' : 'flex flex-col gap-2 px-4 py-4'}>
      {MENU_ORGANIZADOR.map((item) => {
        const actual = ruta === item.href || ruta.startsWith(item.href + '/')
        return (
          <Link
            key={item.href}
            href={item.href}
            aria-current={actual ? 'page' : undefined}
            className={`flex items-center gap-3 min-w-0 max-w-full whitespace-normal [overflow-wrap:anywhere] rounded-lg border px-4 py-2.5 text-sm font-semibold transition ${
              horizontal ? 'shrink-0' : 'w-full'
            } ${
              actual
                ? 'border-pink bg-pink/10 text-white'
                : 'border-transparent text-muted hover:bg-white/5 hover:text-white'
            }`}
          >
            <span className={actual ? 'text-accent' : ''}>
              <Icono tipo={item.icono} />
            </span>
            {item.etiqueta}
          </Link>
        )
      })}
    </nav>
  )
}
