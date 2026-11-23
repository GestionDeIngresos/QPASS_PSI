import Image from 'next/image'
import { esUrlHttp, gradienteRespaldo } from '@/lib/eventos/format'

type Props = {
  id: string
  titulo: string
  fotoUrl: string | null
  className?: string // controla el alto/ancho desde fuera (ej. "h-40 w-full")
  sizes?: string
  principal?: boolean
}

/**
 * Foto del evento. Si no hay foto_url válida, muestra un degradado
 * (igual que las tarjetas del mockup).
 * Optimiza las fotos públicas de nuestro Storage; conserva compatibilidad con URLs externas.
 */
export function EventImage({ id, titulo, fotoUrl, className = '', sizes = '(max-width: 640px) 100vw, (max-width: 1024px) 50vw, 33vw', principal = false }: Props) {
  if (esUrlHttp(fotoUrl)) {
    const storage = process.env.NEXT_PUBLIC_SUPABASE_URL
    let optimizable = false
    try {
      const url = new URL(fotoUrl)
      optimizable = Boolean(storage && url.protocol === 'https:' && !url.search && url.origin === new URL(storage).origin && url.pathname.startsWith('/storage/v1/object/public/eventos/'))
    } catch { /* Una URL externa inválida no debe interrumpir toda la pantalla. */ }
    if (optimizable) {
      return <Image src={fotoUrl} alt={titulo} width={1200} height={800} sizes={sizes}
        loading={principal ? 'eager' : 'lazy'} fetchPriority={principal ? 'high' : 'auto'}
        className={`object-cover ${className}`} />
    }
    return (
      // eslint-disable-next-line @next/next/no-img-element
      <img src={fotoUrl} alt={titulo} loading={principal ? 'eager' : 'lazy'} fetchPriority={principal ? 'high' : 'auto'} decoding="async" className={`object-cover ${className}`} />
    )
  }
  return (
    <div
      role="img"
      aria-label={titulo}
      className={className}
      style={{ backgroundImage: gradienteRespaldo(id) }}
    />
  )
}
