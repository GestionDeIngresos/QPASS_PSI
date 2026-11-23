export type PagoEntrada = {
  id: string
  estado: 'pendiente' | 'confirmado' | 'cancelado' | 'vencido'
  subtotal: number
  cargos: number
  total: number
  venceEn: string
  compraId: string | null
  lineas: { nombre: string; cantidad: number; precio: number }[]
}
export type RespuestaPago = { ok: true; pago: PagoEntrada } | { ok: false; error: string; campo?: 'correo' }
