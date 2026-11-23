'use client'
import { useId, useRef } from 'react'
import { useFormStatus } from 'react-dom'

// Botón de formulario que pide confirmación antes de enviar (acciones destructivas)
export function BotonConfirmar({
  mensaje,
  className,
  children,
  onClick,
  ...props
}: { mensaje: string } & React.ButtonHTMLAttributes<HTMLButtonElement>) {
  const { pending } = useFormStatus()
  const boton = useRef<HTMLButtonElement>(null)
  const modal = useRef<HTMLDialogElement>(null)
  const tituloId = useId()
  const descripcionId = useId()

  function confirmar() {
    const elemento = boton.current
    if (pending || props.disabled || !modal.current?.open || !elemento?.form) return
    modal.current.close()
    // React puede omitir name/value del submitter al despachar una acción.
    // Proyectarlo una sola vez conserva decisiones como "denegar", también con Enter.
    const formulario = elemento.form
    const nombre = elemento.getAttribute('name')
    const campo = nombre ? document.createElement('input') : null
    if (campo) {
      campo.type = 'hidden'
      campo.name = nombre!
      campo.value = elemento.value
      formulario.appendChild(campo)
      elemento.removeAttribute('name')
    }
    try {
      // Conserva formAction y la validación HTML, sin saltarse la Server Action.
      formulario.requestSubmit(elemento)
    } finally {
      campo?.remove()
      if (nombre !== null) elemento.setAttribute('name', nombre)
    }
  }

  return (
    <>
      <button
        {...props}
        ref={boton}
        type="submit"
        disabled={props.disabled || pending}
        aria-busy={pending}
        className={className}
        onClick={(e) => {
          onClick?.(e)
          if (e.defaultPrevented) return
          e.preventDefault()
          if (!pending && !props.disabled) modal.current?.showModal()
        }}
      >
        {pending ? 'Procesando…' : children}
      </button>
        <dialog
          ref={modal}
          aria-labelledby={tituloId}
          aria-describedby={descripcionId}
          onClose={() => boton.current?.focus()}
          onKeyDown={(e) => { if (e.key === 'Escape') e.stopPropagation() }}
          className="fixed inset-0 m-auto w-[calc(100%-2rem)] max-w-md rounded-2xl border border-border bg-card p-6 text-left text-white shadow-[0_0_40px_rgba(157,0,255,0.25)] backdrop:bg-black/75 backdrop:backdrop-blur-sm"
        >
          <h2 id={tituloId} className="text-xl font-bold">Confirmar acción</h2>
          <p id={descripcionId} className="mt-3 text-sm text-muted">{mensaje}</p>
          <div className="mt-6 flex flex-wrap justify-end gap-3">
            <button type="button" autoFocus onClick={() => modal.current?.close()} className="rounded-lg border border-border px-5 py-2.5 text-sm font-semibold text-muted transition hover:border-white hover:text-white">
              Cancelar
            </button>
            <button type="button" onClick={confirmar} className="rounded-lg bg-pink px-5 py-2.5 text-sm font-bold text-white shadow-[0_0_20px_rgba(255,0,122,0.3)] transition hover:bg-pink-hover">
              Sí, confirmar
            </button>
          </div>
        </dialog>
    </>
  )
}
