'use server'

import { prepararCompra } from '@/lib/pagos/actions'
import type { CompraInput } from '@/lib/compras/types'

export async function comprarEntradas(input: CompraInput) {
  return prepararCompra(input)
}
