'use client'

import { useEffect, useRef, useState, useTransition } from 'react'
import { useRouter } from 'next/navigation'
import { cancelarCompra, confirmarCompra } from '@/lib/pagos/actions'
import { CUENTA_QR, MAX_COMPROBANTE } from '@/lib/pagos/config'
import type { PagoEntrada } from '@/lib/pagos/types'
import { formatearPrecio } from '@/lib/eventos/format'
import { Button } from '@/components/ui/Button'
import { completarIntentoCompra } from '@/lib/compras/intento'
import { enviarArchivoPrivado } from '@/lib/archivos/cliente'

export function PagoReserva({ pago, claveIntento, onCambiar }: { pago: PagoEntrada; claveIntento: string; onCambiar: () => void }) {
  const router = useRouter()
  const [pendiente, transicion] = useTransition()
  const [error, setError] = useState('')
  const [archivo, setArchivo] = useState<File | null>(null)
  const [ahora, setAhora] = useState<number | null>(null)
  const [sinQr, setSinQr] = useState(false)
  const ocupado = useRef(false)
  const gratuito = Number(pago.total) === 0
  const vencido = pago.estado === 'vencido' || pago.estado === 'cancelado' || (ahora !== null && ahora >= Date.parse(pago.venceEn))
  useEffect(() => {
    const reloj = setInterval(() => setAhora(Date.now()), 1000)
    return () => clearInterval(reloj)
  }, [])
  const vence = new Date(pago.venceEn).toLocaleTimeString('es-BO', { hour: '2-digit', minute: '2-digit', timeZone: 'America/La_Paz' })

  function enviar(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault()
    if (ocupado.current || vencido || (!gratuito && (!archivo || sinQr))) return
    ocupado.current = true; setError('')
    transicion(async () => {
      try {
        const form = new FormData()
        form.set('pagoId', pago.id)
        if (archivo) form.set('comprobante', archivo)
        const envio = archivo && !gratuito ? await enviarArchivoPrivado(form, archivo, { destino: 'pago', solicitud: pago.id }) : form
        const r = await confirmarCompra(envio)
        if (!r.ok) { setError(r.error); return }
        if (!r.pago.compraId) { setError('No se pudo recuperar la compra. Vuelve a enviar el mismo comprobante; no vuelvas a pagar.'); return }
        completarIntentoCompra(claveIntento)
        router.push(`/compra/confirmacion/${encodeURIComponent(r.pago.compraId)}`)
        router.refresh()
      } catch { setError('No se conoce el resultado. Reenvía el mismo comprobante; no vuelvas a pagar.') }
      finally { ocupado.current = false }
    })
  }
  function cambiar() {
    if (ocupado.current) return
    ocupado.current = true; setError('')
    transicion(async () => {
      try {
        if (pago.estado !== 'cancelado') {
          const r = await cancelarCompra(pago.id)
          if (!r.ok) { setError(r.error ?? 'No se pudo cancelar la reserva.'); return }
        }
        completarIntentoCompra(claveIntento)
        onCambiar()
      } catch { setError('No se pudo cancelar. Inténtalo otra vez.') }
      finally { ocupado.current = false }
    })
  }

  return (
    <section className="mx-auto my-10 w-[calc(100%-2rem)] max-w-3xl rounded-3xl border border-border bg-card p-5 shadow-[0_0_40px_rgba(255,0,122,0.12)] sm:p-9">
      <p className="text-xs font-bold uppercase tracking-widest text-cyan">{gratuito ? 'Confirma tus entradas' : 'Último paso · Pago por QR'}</p>
      <h1 className="mt-2 text-3xl font-extrabold text-white">{gratuito ? 'Reserva gratuita' : 'Escanea y adjunta tu comprobante'}</h1>
      <ul className="my-5 space-y-2 text-sm text-muted">
        {pago.lineas.map((l, i) => <li key={i} className="flex justify-between gap-3"><span>{l.cantidad} × {l.nombre}</span><span>{formatearPrecio(Number(l.precio) * l.cantidad)}</span></li>)}
      </ul>
      <dl className="space-y-2 border-y border-border py-4 text-sm text-muted">
        <div className="flex justify-between"><dt>Subtotal</dt><dd>{formatearPrecio(Number(pago.subtotal))}</dd></div>
        <div className="flex justify-between"><dt>Gastos de servicio (7 %)</dt><dd>{formatearPrecio(Number(pago.cargos))}</dd></div>
        <div className="flex justify-between text-xl font-extrabold text-accent"><dt>Total a pagar</dt><dd>{formatearPrecio(Number(pago.total))}</dd></div>
      </dl>
      <p className={`my-4 text-sm ${vencido ? 'text-red-400' : 'text-cyan'}`} role="status">{vencido ? 'La reserva venció o fue cancelada. No realices un pago con esta reserva.' : `Cupo reservado hasta las ${vence} (hora de Bolivia).`}</p>
      {!gratuito && !vencido && <div className="grid items-start gap-6 sm:grid-cols-2">
        <div className="rounded-2xl bg-white p-3 text-center">
          {/* La imagen original conserva el QR bancario, sin regenerarlo ni recortarlo. */}
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src="/api/pagos/qr" alt={`QR bancario de ${CUENTA_QR.titular}`} className="mx-auto h-auto w-full" onError={() => setSinQr(true)} />
          {sinQr && <p role="alert" className="p-3 text-sm text-red-700">No se pudo cargar el QR. No realices ningún pago.</p>}
          {!sinQr && <a href="/api/pagos/qr" download="qr-pago-qpass.jpeg" className="mt-2 inline-block rounded-lg px-3 py-2 text-sm font-bold text-[#C0005C] underline">Guardar QR para pagar desde este celular</a>}
        </div>
        <div className="space-y-4 text-sm text-muted">
          <p>1. Escanea el QR con tu aplicación bancaria e ingresa exactamente <strong className="text-white">{formatearPrecio(Number(pago.total))}</strong>. El QR no fija el monto.</p>
          <p>2. Confirma que el destinatario sea <strong className="text-white">{CUENTA_QR.titular}</strong>, cuenta {CUENTA_QR.cuenta} del {CUENTA_QR.banco}.</p>
          <p>3. Guarda el comprobante completo y adjúntalo aquí. Debe mostrar el destinatario y el monto en bolivianos.</p>
          <p className="rounded-xl border border-border bg-bg p-3 text-xs">Se comprobarán los datos del documento. Esta lectura no constituye una confirmación del banco. No hay devolución automática por pagos equivocados.</p>
        </div>
      </div>}
      <form onSubmit={enviar} className="mt-6 space-y-4">
        {!gratuito && !vencido && <div>
          <label htmlFor="comprobante-pago" className="mb-2 block text-sm font-bold text-white">Comprobante bancario</label>
          <input id="comprobante-pago" type="file" accept="image/jpeg,image/png,image/webp,application/pdf" required disabled={pendiente}
            className="block w-full rounded-xl border border-border bg-bg p-3 text-sm text-muted file:mr-3 file:rounded-lg file:border-0 file:bg-pink file:px-3 file:py-2 file:font-bold file:text-white"
            onChange={e => {
              const file = e.target.files?.[0] ?? null
              setError(''); setArchivo(null)
              if (file && (file.size === 0 || file.size > MAX_COMPROBANTE)) { setError('Selecciona un archivo de hasta 5 MB.'); e.target.value = ''; return }
              setArchivo(file)
            }} />
          <p className="mt-2 text-xs text-muted">JPG, PNG, WEBP o PDF · Hasta 5 MB y 3 páginas.</p>
        </div>}
        {error && <p role="alert" className="rounded-xl border border-red-400/30 bg-red-400/10 p-4 text-sm text-red-400">{error}</p>}
        {pendiente && <p role="status" className="text-sm text-cyan">Procesando… La lectura puede tardar unos segundos. No cierres esta pantalla ni vuelvas a pagar.</p>}
        <Button type="submit" disabled={pendiente || vencido || (!gratuito && (!archivo || sinQr))}>{pendiente ? 'Procesando…' : gratuito ? 'Confirmar entradas gratuitas' : 'Validar comprobante y obtener entradas'}</Button>
        <p className="text-xs text-muted">Si ya pagaste y la reserva venció o el comprobante no se puede leer, consérvalo y contacta al administrador. No repitas el pago.</p>
        <button type="button" disabled={pendiente} onClick={cambiar} className="text-sm text-accent underline disabled:opacity-50">{vencido ? 'Empezar otra reserva (solo si no pagué)' : 'Cambiar selección (solo si todavía no pagué)'}</button>
      </form>
    </section>
  )
}
