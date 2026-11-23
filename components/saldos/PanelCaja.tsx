import Link from 'next/link'
import { AccionesCuenta } from '@/components/AccionesCuenta'
import { exigirPersonal } from '@/lib/saldos/server'
import { CajaNav } from './CajaNav'
import type { RolCaja } from '@/lib/saldos/types'
export async function PanelCaja({
  rol,
  children
}: {
  rol: RolCaja
  children: React.ReactNode
}) {
  const { user, perfil } = await exigirPersonal(rol)
  const logo = (className: string) => <Link href="/" className={`flex items-center gap-2 text-xl font-bold text-white ${className}`}><span className="h-2 w-2 rounded-full bg-pink"/><span className="underline decoration-pink underline-offset-4">Q</span>Pass</Link>
  return (
    <div className="flex min-h-screen bg-bg">
      <aside className="hidden w-64 shrink-0 border-r border-border bg-bg lg:block">
        {logo('px-6 py-6')}
        <CajaNav rol={rol}/>
      </aside>
      <div className="flex min-w-0 flex-1 flex-col">
      <header className="flex flex-wrap items-center justify-between gap-4 border-b border-border bg-bg/70 px-6 py-4 md:px-10">
        {logo('lg:hidden')}
        <div className="leading-tight">
          <p className="text-sm font-semibold text-white">{perfil?.nombre}</p>
          <p className="text-xs font-semibold text-accent">{rol === 'recargador' ? 'Panel Recargador' : 'Panel Devoluciones'}</p>
        </div>
        <AccionesCuenta
          perfil={{
            nombre: perfil?.nombre ?? '',
            correo: user.email ?? '',
            rol: perfil?.rol ?? rol
          }}
        />
      </header>
      <div className="border-b border-border bg-bg lg:hidden"><CajaNav rol={rol} horizontal/></div>
      <main className="mx-auto w-full max-w-6xl flex-1 space-y-6 px-4 py-8 sm:px-6 md:px-10">
        {children}
      </main>
      </div>
    </div>
  )
}
