export default function Loading() {
  return (
    <div role="status" aria-live="polite" className="mx-auto w-full max-w-7xl px-6 py-12 md:px-10">
      <h1 className="text-3xl font-extrabold text-white">Cargando eventos…</h1>
      <p className="mt-3 text-muted">Estamos preparando los eventos disponibles.</p>
      <div aria-hidden="true" className="mt-8 grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
        {[1, 2, 3, 4].map((id) => <div key={id} className="h-64 animate-pulse rounded-2xl border border-border bg-card motion-reduce:animate-none" />)}
      </div>
    </div>
  )
}
