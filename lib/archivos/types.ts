export type DestinoArchivo = 'pago' | 'acceso' | 'devolucion'
export type CargaArchivo = { destino: DestinoArchivo; solicitud: string; eventoId?: number; tipo: string; tamano: number; sha256: string }
export type PermisoCarga = { ok: true; bucket: string; ruta: string; token: string | null } | { ok: false; error: string }
