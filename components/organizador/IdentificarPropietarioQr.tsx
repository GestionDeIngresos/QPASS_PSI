'use client'

import { useRef, useState, useTransition } from 'react'
import { LectorQr } from '@/components/qr/LectorQr'
import { consultarPropietarioQr } from '@/app/organizador/identificar-qr/actions'
import type { PropietarioQr } from '@/lib/organizador/propietario-qr'

export function IdentificarPropietarioQr({ eventos }: { eventos: { id: number; titulo: string }[] }) {
  const [evento, setEvento] = useState(String(eventos[0]?.id ?? ''))
  const [codigo, setCodigo] = useState('')
  const [propietario, setPropietario] = useState<PropietarioQr | null>(null)
  const [mensaje, setMensaje] = useState('')
  const [pendiente, transicion] = useTransition()
  const ocupado = useRef(false)
  function consultar(valor: string) {
    if (ocupado.current || !valor.trim() || !evento) return
    ocupado.current = true; setPropietario(null); setMensaje('')
    transicion(async () => {
      try {
        const r = await consultarPropietarioQr(Number(evento), valor)
        if (!r.ok) setMensaje(r.error)
        else if (!r.propietario) setMensaje('No se encontró una entrada o manilla vinculada a ese QR en el evento seleccionado.')
        else setPropietario(r.propietario)
      } catch { setMensaje('No se pudo conectar. Intenta consultar el QR nuevamente.') }
      finally { ocupado.current = false }
    })
  }
  return <form onSubmit={e => { e.preventDefault(); consultar(codigo) }} className="space-y-5 rounded-2xl border border-border bg-card p-5 sm:p-7">
    <label className="block text-sm font-semibold" htmlFor="evento-propietario-qr">Tu evento</label>
    <select id="evento-propietario-qr" value={evento} disabled={pendiente} required className="w-full rounded-lg border border-border bg-bg p-3 text-sm text-white"
      onChange={e => { setEvento(e.target.value); setCodigo(''); setPropietario(null); setMensaje('') }}>
      {eventos.map(e => <option key={e.id} value={e.id}>{e.titulo}</option>)}
    </select>
    <LectorQr disabled={pendiente} onCodigo={v => { setCodigo(v); consultar(v) }} />
    <label className="block text-sm font-semibold" htmlFor="codigo-propietario-qr">Código QR de la entrada o manilla</label>
    <input id="codigo-propietario-qr" required maxLength={255} autoComplete="off" value={codigo} disabled={pendiente}
      onChange={e => { setCodigo(e.target.value); setPropietario(null); setMensaje('') }}
      placeholder="Escanea el QR o pega su código" className="w-full rounded-lg border border-border bg-bg p-3 text-sm text-white" />
    <button type="submit" disabled={pendiente || !codigo.trim()} className="rounded-lg bg-pink px-5 py-3 text-sm font-bold text-white transition hover:bg-pink-hover disabled:opacity-40">
      {pendiente ? 'Consultando…' : 'Consultar propietario'}
    </button>
    {mensaje && <p role="status" className="rounded-xl border border-border bg-bg p-4 text-sm text-muted">{mensaje}</p>}
    {propietario && <section aria-label="Propietario identificado" role="status" className="space-y-4 rounded-xl border border-cyan/50 bg-cyan/5 p-5">
      <h2 className="text-lg font-bold text-cyan">Propietario identificado</h2>
      <dl className="space-y-3 text-sm">
        <div><dt className="text-muted">Nombre completo</dt><dd className="mt-1 break-words text-lg font-semibold text-white">{propietario.nombreCompleto}</dd></div>
        <div><dt className="text-muted">Correo electrónico</dt><dd className="mt-1 break-all font-semibold text-white">{propietario.correo}</dd></div>
        <div><dt className="text-muted">Evento</dt><dd className="mt-1 break-words text-white">{propietario.evento}</dd></div>
        <div><dt className="text-muted">Entrada</dt><dd className="mt-1 text-white">{propietario.origen === 'fisico' ? 'Manilla física' : 'QR de entrada'} · {propietario.estadoEntrada}</dd></div>
      </dl>
    </section>}
    <p className="text-xs text-muted">Consulta informativa para atención al asistente. El escaneo conserva el estado de la entrada y su saldo.</p>
  </form>
}
