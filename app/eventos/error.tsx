'use client'

export default function ErrorEventos() {
  return (
    <div role="alert" className="mx-auto my-12 max-w-xl rounded-2xl border border-border bg-card p-6">
      <h1 className="text-2xl font-bold text-white">No pudimos cargar los eventos</h1>
      <p className="mt-3 text-muted">Comprueba tu conexión y vuelve a intentarlo.</p>
      <button type="button" onClick={() => window.location.reload()} className="mt-6 rounded-lg bg-pink px-5 py-3 font-bold text-white hover:bg-pink-hover">
        Volver a cargar
      </button>
    </div>
  )
}
