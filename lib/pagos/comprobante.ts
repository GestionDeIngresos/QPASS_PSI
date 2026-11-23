import { CUENTA_QR } from './config'

const normalizar = (s: string) => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toUpperCase().replace(/[^A-Z0-9.,\n$]/g, ' ').replace(/[ \t]+/g, ' ')

/** Moneda a centavos, sin comparaciones de coma flotante ni redondear importes incorrectos. */
export function centavos(texto: string): number | null {
  const s = texto.trim().replace(/\s/g, '')
  if (!/^\d+(?:[.,]\d+)*$/.test(s)) return null
  const decimal = /[.,]\d{2}$/.exec(s)
  const entero = decimal ? s.slice(0, -3) : s
  if (decimal && entero.includes(decimal[0][0])) return null
  if (/[.,]/.test(entero) && !/^\d{1,3}(?:[.,]\d{3})*$/.test(entero)) return null
  if (!decimal && /[.,]/.test(s)) return null
  const n = Number(entero.replace(/[.,]/g, '')) * 100 + (decimal ? Number(s.slice(-2)) : 0)
  return Number.isSafeInteger(n) && n > 0 ? n : null
}

export type LecturaComprobante = { ok: true; referencia: string | null } | { ok: false; error: string }

export function validarTextoComprobante(texto: string, total: number): LecturaComprobante {
  const t = normalizar(texto).slice(0, 50000)
  const fallo = (error: string): LecturaComprobante => ({ ok: false, error })
  if (t.length < 35 || !/(TRANSFERENCIA|TRANSACCION|COMPROBANTE|OPERACION|PAGO|ENVIASTE|ENVIADO|YAPE|YAPEASTE)/.test(t)) {
    return fallo('No pudimos reconocer un comprobante de pago. Adjunta el comprobante completo y legible del banco.')
  }
  if (/(RECHAZAD[AO]|FALLID[AO]|ANULAD[AO]|CANCELAD[AO]|PENDIENTE|NO REALIZAD[AO]|NO EXITOS[AO]|NO COMPLETAD[AO])/.test(t)) {
    return fallo('El comprobante no indica un pago completado. Revisa la operación en tu banco.')
  }
  // El nombre debe estar en un campo de destino; coincidir con el remitente no basta.
  const titular = normalizar(CUENTA_QR.titular).replace(/\s/g, '')
  const destinos = [...t.matchAll(/(?:(?:BENEFICIARIO|DESTINATARIO|DESTINO|TRANSFERENCIA A|ENVIADO A|ENVIASTE A|PAGASTE A|A NOMBRE DE|PARA)(?:\s|$)|(?:^|\n)\s*A\s*\n)/g)]
  const nombreDestino = destinos.some(m => {
    const parte = t.slice(m.index! + m[0].length, m.index! + m[0].length + 170)
      .split(/\b(?:ORIGEN|REMITENTE|ORDENANTE|MONTO|IMPORTE|TOTAL|FECHA|REFERENCIA|CONCEPTO|MOTIVO)\b/)[0]
    return parte.replace(/\s/g, '').includes(titular)
  })
  if (!nombreDestino) return fallo(`No pudimos confirmar que el destinatario sea ${CUENTA_QR.titular}. Adjunta un comprobante que muestre su nombre en el destino.`)
  if (/\b(?:USD|DOLARES|PEN|SOLES|EUR)\b|\$/.test(t)) return fallo('El comprobante debe corresponder a un pago en bolivianos (Bs).')
  const moneda = /(?:\bBS\b|\bBOB\b|BOLIVIANOS)/.test(t)
  if (!moneda) return fallo('No pudimos identificar la moneda del pago. El comprobante debe mostrar bolivianos (Bs).')
  const montos = new Set<number>()
  // Preferir el monto transferido: el total debitado puede incluir comisión bancaria.
  const campos = [...t.matchAll(/\b(?:MONTO(?: TRANSFERIDO| ENVIADO| PAGADO)?|IMPORTE(?: TRANSFERIDO| ENVIADO| PAGADO)?)\b/g)]
  const etiquetas = campos.length ? campos : [...t.matchAll(/\b(?:TOTAL(?: PAGADO| TRANSFERIDO)?|PAGASTE|ENVIASTE|YAPEASTE)\b/g)]
  for (const m of etiquetas) {
    const resto = t.slice(m.index! + m[0].length, m.index! + m[0].length + 65)
    const cifra = /^\s*(?:(?:BS\.?|BOB|BOLIVIANOS)\s*)?(\d+(?:[.,]\d+)*)(?!\d)/.exec(resto)
    const valor = cifra ? centavos(cifra[1]) : null
    if (valor !== null) montos.add(valor)
  }
  if (montos.size !== 1) return fallo('No pudimos leer un único monto transferido. Adjunta una imagen nítida o el PDF original del comprobante.')
  if (![...montos].includes(Math.round(total * 100))) return fallo(`El importe del comprobante no coincide con el total de Bs ${total.toFixed(2)}. Revisa el comprobante antes de continuar.`)
  const referencia = /(?:NUMERO DE OPERACION|NRO\.? (?:DE )?(?:OPERACION|TRANSACCION)|N[Oº°.]?\.? (?:DE )?(?:OPERACION|TRANSACCION)|CODIGO (?:DE )?(?:OPERACION|TRANSACCION)|REFERENCIA)\s*([A-Z0-9][A-Z0-9 -]{4,45})/.exec(t)
  const ref = referencia?.[1].split('\n')[0].replace(/[^A-Z0-9]/g, '')
  const banco = /\b(BCP|BNB|BISA|YAPE|MERCANTIL|UNION|ECONOMICO|GANADERO|FIE|SOL)\b/.exec(t)?.[1] ?? 'BANCO'
  return { ok: true, referencia: ref && /\d/.test(ref) && ref.length >= 6 ? `${banco}:${ref}` : null }
}
