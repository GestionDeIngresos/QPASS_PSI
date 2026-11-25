'use client'
import { useRef, type InputHTMLAttributes } from 'react'
export function NumericInput({ onChange, onKeyDown, value, defaultValue, inputMode, step, min, max, ...props }: InputHTMLAttributes<HTMLInputElement>) {
  const anterior = useRef(String(value ?? defaultValue ?? ''))
  const decimal = inputMode === 'decimal' || (step !== undefined && Number(step) < 1)
  return <input {...props} type="text" inputMode={decimal ? 'decimal' : 'numeric'}
    pattern={decimal ? '[0-9]+([.][0-9]{1,2})?' : '[0-9]+'}
    value={value} defaultValue={defaultValue}
    onKeyDown={e => {
      if (!e.ctrlKey && !e.metaKey && (/^[eE+\-]$/.test(e.key) || (!decimal && /^[.,]$/.test(e.key)))) e.preventDefault()
      onKeyDown?.(e)
    }}
    onChange={e => {
      const v = e.currentTarget.value
      if (!(decimal ? /^\d*(?:\.\d{0,2})?$/ : /^\d*$/).test(v)) {
        e.currentTarget.value = String(value ?? anterior.current)
        return
      }
      anterior.current = v
      const fuera = v !== '' && ((min !== undefined && Number(v) < Number(min)) || (max !== undefined && Number(v) > Number(max)))
      e.currentTarget.setCustomValidity(fuera ? 'El valor queda fuera del rango permitido.' : '')
      onChange?.(e)
    }} />
}
