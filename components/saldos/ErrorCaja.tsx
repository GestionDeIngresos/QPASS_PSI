'use client'
export default function ErrorCaja({ retry }: { retry: () => void }) {
  return (
    <div role="alert" className="space-y-4 rounded-xl border border-pink p-6">
      <h2 className="text-xl font-bold">No se pudo cargar el módulo</h2>
      <p>
        Revisa tu conexión y vuelve a intentarlo. Si el problema continúa, contacta al administrador.
      </p>
      <button
        className="rounded-lg bg-pink px-4 py-2 font-bold"
        onClick={retry}
      >
        Reintentar
      </button>
    </div>
  )
}
