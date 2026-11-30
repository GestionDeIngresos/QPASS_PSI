export const CUENTA_QR = {
  titular: 'Alan Gael Herbas Robles',
  banco: 'BCP',
  cuenta: '201-52364078-3-89',
  // Sincronizar tambien el limite de preparar_pago_entrada_qr mediante una migracion.
  vence: '2026-12-31T00:00:00-04:00',
} as const

export const MAX_COMPROBANTE = 5 * 1024 * 1024
export function qrVigente() { return Date.now() < Date.parse(CUENTA_QR.vence) }
