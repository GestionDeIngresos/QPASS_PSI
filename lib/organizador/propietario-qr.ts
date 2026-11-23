export type PropietarioQr = {
  nombreCompleto: string
  correo: string
  evento: string
  origen: 'digital' | 'fisico'
  estadoEntrada: string
}
export type ResultadoPropietarioQr = { ok: true; propietario: PropietarioQr | null } | { ok: false; error: string }
