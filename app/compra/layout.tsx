import { exigirCliente } from '@/lib/auth/cliente'

export default async function Layout({ children }: { children: React.ReactNode }) {
  await exigirCliente()
  return children
}
