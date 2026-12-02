-- QPass: esquema de aplicacion vigente, exportado el 23/11/2026.

-- SOLO para un proyecto Supabase NUEVO. No ejecutar sobre la base existente.

-- Auth, Storage y roles de plataforma deben estar instalados por Supabase.

begin;

set local search_path=public,extensions;

set local check_function_bodies=off;

do $$begin if exists(select 1 from pg_tables where schemaname='public') then raise exception 'BASE_NO_VACIA: no se modifica una instalacion existente'; end if; end$$;

create type public."estado_entrada" as enum ('activa','usada','reportada','anulada');

create type public."estado_evento" as enum ('borrador','pendiente_aprobacion','aprobado','publicado');

create type public."estado_pago" as enum ('pendiente','confirmado','fallido');

create type public."estado_reporte" as enum ('pendiente','solucionado');

create type public."estado_solicitud" as enum ('en_revision','aprobada','rechazada');

create type public."resultado_acceso" as enum ('permitido','denegado');

create type public."rol_usuario" as enum ('admin','cliente','recargador','supervisor','devolucion','negocio','ayudante','escaneador','organizador');

create type public."tipo_acceso_evento" as enum ('qr_digital','qr_fisico');

create sequence public."vinculos_qr_fisico_id_seq";

create sequence public."negocios_id_seq";

create sequence public."productos_id_seq";

create sequence public."ayudantes_id_seq";

create sequence public."ventas_id_seq";

create sequence public."venta_items_id_seq";

create sequence public."categorias_evento_id_seq";

create sequence public."solicitudes_organizador_id_seq";

create sequence public."eventos_id_seq";

create sequence public."tipos_ticket_id_seq";

create sequence public."compras_id_seq";

create sequence public."entradas_id_seq";

create sequence public."reportes_entrada_id_seq";

create sequence public."saldos_puntos_id_seq";

create sequence public."solicitudes_devolucion_id_seq";

create sequence public."devoluciones_id_seq";

create sequence public."asignaciones_staff_id_seq";

create sequence public."recargas_id_seq";

create sequence public."reportes_recarga_id_seq";

create sequence public."registros_acceso_id_seq";

create sequence public."reportes_acceso_id_seq";

create sequence public."lotes_qr_fisico_id_seq";

create table public."asignaciones_staff" (
  "id" integer default nextval('asignaciones_staff_id_seq'::regclass) not null,
  "usuario_id" uuid not null,
  "evento_id" integer not null,
  "rol_staff" rol_usuario not null,
  "asignado_en" timestamp with time zone default now() not null
);

create table public."auditoria_accesos" (
  "id" bigint generated always as identity not null,
  "registro_id" integer not null,
  "actor_id" uuid not null,
  "motivo" text not null,
  "antes" jsonb not null,
  "despues" jsonb not null,
  "creado_en" timestamp with time zone default now() not null
);

create table public."ayudantes" (
  "id" integer default nextval('ayudantes_id_seq'::regclass) not null,
  "negocio_id" integer not null,
  "usuario_id" uuid not null,
  "activo" boolean default true not null
);

create table public."ayudantes_altas_autorizadas" (
  "usuario_id" uuid not null,
  "dueno_id" uuid not null
);

create table public."categorias_evento" (
  "id" integer default nextval('categorias_evento_id_seq'::regclass) not null,
  "nombre" character varying(80) not null,
  "descripcion" text,
  "estado" boolean default true not null
);

create table public."compras" (
  "id" integer default nextval('compras_id_seq'::regclass) not null,
  "comprador_id" uuid not null,
  "subtotal" numeric(10,2) not null,
  "cargos_servicio" numeric(10,2) default 0 not null,
  "total" numeric(10,2) not null,
  "estado_pago" estado_pago default 'pendiente'::estado_pago not null,
  "comprobante_url" text,
  "creado_en" timestamp with time zone default now() not null,
  "metodo_pago" text default 'simulado'::text not null
);

create table public."devb_conversion" (
  "evento_id" integer not null,
  "bs_por_punto" numeric(16,6) not null,
  "acuerdo" text not null,
  "actualizado_en" timestamp with time zone default now() not null
);

create table public."devb_movimientos" (
  "id" bigint generated always as identity not null,
  "actor_id" uuid not null,
  "usuario_id" uuid not null,
  "evento_id" integer not null,
  "tipo" text not null,
  "solicitud" uuid not null,
  "payload" jsonb not null,
  "respuesta" jsonb not null,
  "delta" numeric(10,2) not null,
  "saldo_antes" numeric(10,2) not null,
  "saldo_despues" numeric(10,2) not null,
  "recarga_id" integer,
  "devolucion_id" integer,
  "creado_en" timestamp with time zone default now() not null
);

create table public."devc_parametros" (
  "clave" text not null,
  "valor" integer not null,
  "actualizado_en" timestamp with time zone default now() not null
);

create table public."devoluciones" (
  "id" integer default nextval('devoluciones_id_seq'::regclass) not null,
  "solicitud_id" integer,
  "usuario_id" uuid not null,
  "encargado_id" uuid not null,
  "monto" numeric(10,2) not null,
  "comprobante_url" text,
  "foto_usuario_url" text,
  "procesado_en" timestamp with time zone default now() not null,
  "evento_id" integer,
  "importe_simulado" numeric(10,2),
  "tasa" numeric(16,6)
);

create table public."entradas" (
  "id" integer default nextval('entradas_id_seq'::regclass) not null,
  "compra_id" integer not null,
  "tipo_ticket_id" integer not null,
  "usuario_destino_id" uuid not null,
  "codigo_qr" character varying(255) not null,
  "estado" estado_entrada default 'activa'::estado_entrada not null,
  "creado_en" timestamp with time zone default now() not null
);

create table public."eventos" (
  "id" integer default nextval('eventos_id_seq'::regclass) not null,
  "organizador_id" uuid not null,
  "categoria_id" integer,
  "titulo" character varying(160) not null,
  "descripcion" text,
  "foto_url" text,
  "ubicacion" character varying(255),
  "mapa_url" text,
  "fecha_evento" timestamp with time zone not null,
  "tipo_acceso" tipo_acceso_evento default 'qr_digital'::tipo_acceso_evento not null,
  "estado" estado_evento default 'borrador'::estado_evento not null,
  "destacado_carrusel" boolean default false not null,
  "creado_en" timestamp with time zone default now() not null,
  "fecha_fin" timestamp with time zone,
  "visible_landing" boolean default true not null,
  "version_edicion" bigint default 1 not null
);

create table public."intentos_compra_prueba" (
  "usuario_id" uuid not null,
  "solicitud_id" uuid not null,
  "seleccion" jsonb not null,
  "respuesta" jsonb not null,
  "creado_en" timestamp with time zone default now() not null
);

create table public."lotes_qr_fisico" (
  "id" integer default nextval('lotes_qr_fisico_id_seq'::regclass) not null,
  "evento_id" integer not null,
  "cantidad" integer not null,
  "generado_por" uuid not null,
  "generado_en" timestamp with time zone default now() not null,
  "solicitud_id" uuid
);

create table public."negocios" (
  "id" integer default nextval('negocios_id_seq'::regclass) not null,
  "dueno_id" uuid not null,
  "nombre" character varying(120) not null,
  "descripcion" text,
  "estado" boolean default true not null,
  "creado_en" timestamp with time zone default now() not null
);

create table public."negocios_eventos" (
  "negocio_id" integer not null,
  "evento_id" integer not null,
  "activo" boolean default false not null,
  "contrato" text default 'reservas_conservadoras_v1'::text not null
);

create table public."pagos_entrada_qr" (
  "id" uuid not null,
  "comprador_id" uuid not null,
  "destino_id" uuid not null,
  "evento_id" integer,
  "seleccion" jsonb not null,
  "subtotal" numeric(10,2) not null,
  "cargos" numeric(10,2) not null,
  "total" numeric(10,2) not null,
  "estado" text default 'pendiente'::text not null,
  "creado_en" timestamp with time zone default now() not null,
  "vence_en" timestamp with time zone not null,
  "compra_id" integer,
  "comprobante_ruta" text,
  "comprobante_sha256" text,
  "referencia" text
);

create table public."pagos_entrada_qr_lineas" (
  "id" bigint generated always as identity not null,
  "pago_id" uuid not null,
  "ticket_id" integer,
  "ticket_ref" integer not null,
  "nombre" text not null,
  "precio" numeric(10,2) not null,
  "cantidad" integer not null,
  "limite" integer
);

create table public."productos" (
  "id" integer default nextval('productos_id_seq'::regclass) not null,
  "negocio_id" integer not null,
  "nombre" character varying(120) not null,
  "descripcion" text,
  "precio" numeric(10,2) not null,
  "disponible" boolean default true not null
);

create table public."recargas" (
  "id" integer default nextval('recargas_id_seq'::regclass) not null,
  "recargador_id" uuid not null,
  "usuario_id" uuid not null,
  "evento_id" integer not null,
  "monto" numeric(10,2) not null,
  "creado_en" timestamp with time zone default now() not null,
  "puntos" numeric(10,2),
  "tasa" numeric(16,6)
);

create table public."registros_acceso" (
  "id" integer default nextval('registros_acceso_id_seq'::regclass) not null,
  "supervisor_id" uuid not null,
  "entrada_id" integer not null,
  "resultado" resultado_acceso not null,
  "foto_url" text,
  "registrado_en" timestamp with time zone default now() not null,
  "solicitud_id" uuid,
  "codigo_leido" text,
  "observacion" text default ''::text not null,
  "eliminado" boolean default false not null,
  "version" integer default 1 not null
);

create table public."reportes_acceso" (
  "id" integer default nextval('reportes_acceso_id_seq'::regclass) not null,
  "registro_acceso_id" integer not null,
  "usuario_id" uuid not null,
  "descripcion" text not null,
  "estado" estado_reporte default 'pendiente'::estado_reporte not null,
  "creado_en" timestamp with time zone default now() not null,
  "solicitud_id" uuid
);

create table public."reportes_entrada" (
  "id" integer default nextval('reportes_entrada_id_seq'::regclass) not null,
  "entrada_id" integer not null,
  "usuario_id" uuid not null,
  "descripcion" text not null,
  "estado" estado_reporte default 'pendiente'::estado_reporte not null,
  "creado_en" timestamp with time zone default now() not null,
  "solicitud_id" uuid
);

create table public."reportes_recarga" (
  "id" integer default nextval('reportes_recarga_id_seq'::regclass) not null,
  "recarga_id" integer not null,
  "usuario_id" uuid not null,
  "descripcion" text not null,
  "estado" estado_reporte default 'pendiente'::estado_reporte not null,
  "creado_en" timestamp with time zone default now() not null,
  "solicitud_id" uuid
);

create table public."saldos_puntos" (
  "id" integer default nextval('saldos_puntos_id_seq'::regclass) not null,
  "usuario_id" uuid not null,
  "evento_id" integer not null,
  "saldo" numeric(10,2) default 0 not null,
  "reservado" numeric(10,2) default 0 not null
);

create table public."solicitudes_devolucion" (
  "id" integer default nextval('solicitudes_devolucion_id_seq'::regclass) not null,
  "usuario_id" uuid not null,
  "evento_id" integer not null,
  "monto_solicitado" numeric(10,2) not null,
  "qr_bancario_url" text not null,
  "estado" estado_solicitud default 'en_revision'::estado_solicitud not null,
  "creado_en" timestamp with time zone default now() not null,
  "liquidada_en" timestamp with time zone,
  "cancelada_en" timestamp with time zone
);

create table public."solicitudes_organizador" (
  "id" integer default nextval('solicitudes_organizador_id_seq'::regclass) not null,
  "usuario_id" uuid not null,
  "estado" estado_solicitud default 'en_revision'::estado_solicitud not null,
  "solicitado_en" timestamp with time zone default now() not null,
  "revisado_en" timestamp with time zone,
  "revisado_por" uuid,
  "evento_id" integer
);

create table public."tipos_ticket" (
  "id" integer default nextval('tipos_ticket_id_seq'::regclass) not null,
  "evento_id" integer not null,
  "nombre" character varying(80) not null,
  "descripcion" text,
  "precio" numeric(10,2) not null,
  "cantidad_disponible" integer not null,
  "limite_por_usuario" integer default 1 not null,
  "version_edicion" bigint default 1 not null
);

create table public."usuarios" (
  "id" uuid not null,
  "nombre" character varying(120) not null,
  "carnet_identidad" character varying(20),
  "correo" character varying(160) not null,
  "rol" rol_usuario default 'cliente'::rol_usuario not null,
  "foto_perfil_url" text,
  "creado_en" timestamp with time zone default now() not null,
  "actualizado_en" timestamp with time zone default now() not null,
  "activo" boolean default true not null
);

create table public."venta_items" (
  "id" integer default nextval('venta_items_id_seq'::regclass) not null,
  "venta_id" integer not null,
  "producto_id" integer not null,
  "cantidad" integer not null,
  "precio_unitario" numeric(10,2) not null,
  "producto_nombre_historico" text
);

create table public."ventas" (
  "id" integer default nextval('ventas_id_seq'::regclass) not null,
  "ayudante_id" integer not null,
  "negocio_id" integer not null,
  "cliente_id" uuid not null,
  "evento_id" integer not null,
  "total" numeric(10,2) not null,
  "comprobante_url" text,
  "creado_en" timestamp with time zone default now() not null,
  "solicitud_id" uuid,
  "solicitud_payload" jsonb,
  "confirmada_en" timestamp with time zone,
  "negocio_nombre_historico" text,
  "entrada_id" integer,
  "cobrador_id" uuid,
  "respuesta" jsonb
);

create table public."vinculos_qr_fisico" (
  "id" integer default nextval('vinculos_qr_fisico_id_seq'::regclass) not null,
  "lote_id" integer not null,
  "codigo_qr" character varying(255) not null,
  "carnet_identidad" character varying(50),
  "foto_carnet_url" text,
  "usuario_id" uuid,
  "vinculado_en" timestamp with time zone,
  "entrada_id" integer
);

alter sequence asignaciones_staff_id_seq owned by public."asignaciones_staff"."id";

alter sequence ayudantes_id_seq owned by public."ayudantes"."id";

alter sequence categorias_evento_id_seq owned by public."categorias_evento"."id";

alter sequence compras_id_seq owned by public."compras"."id";

alter sequence devoluciones_id_seq owned by public."devoluciones"."id";

alter sequence entradas_id_seq owned by public."entradas"."id";

alter sequence eventos_id_seq owned by public."eventos"."id";

alter sequence lotes_qr_fisico_id_seq owned by public."lotes_qr_fisico"."id";

alter sequence negocios_id_seq owned by public."negocios"."id";

alter sequence productos_id_seq owned by public."productos"."id";

alter sequence recargas_id_seq owned by public."recargas"."id";

alter sequence registros_acceso_id_seq owned by public."registros_acceso"."id";

alter sequence reportes_acceso_id_seq owned by public."reportes_acceso"."id";

alter sequence reportes_entrada_id_seq owned by public."reportes_entrada"."id";

alter sequence reportes_recarga_id_seq owned by public."reportes_recarga"."id";

alter sequence saldos_puntos_id_seq owned by public."saldos_puntos"."id";

alter sequence solicitudes_devolucion_id_seq owned by public."solicitudes_devolucion"."id";

alter sequence solicitudes_organizador_id_seq owned by public."solicitudes_organizador"."id";

alter sequence tipos_ticket_id_seq owned by public."tipos_ticket"."id";

alter sequence venta_items_id_seq owned by public."venta_items"."id";

alter sequence ventas_id_seq owned by public."ventas"."id";

alter sequence vinculos_qr_fisico_id_seq owned by public."vinculos_qr_fisico"."id";

alter table public."ventas" add constraint "ventas_pkey" PRIMARY KEY (id);

alter table public."usuarios" add constraint "usuarios_pkey" PRIMARY KEY (id);

alter table public."categorias_evento" add constraint "categorias_evento_pkey" PRIMARY KEY (id);

alter table public."solicitudes_organizador" add constraint "solicitudes_organizador_pkey" PRIMARY KEY (id);

alter table public."eventos" add constraint "eventos_pkey" PRIMARY KEY (id);

alter table public."venta_items" add constraint "venta_items_pkey" PRIMARY KEY (id);

alter table public."tipos_ticket" add constraint "tipos_ticket_pkey" PRIMARY KEY (id);

alter table public."compras" add constraint "compras_pkey" PRIMARY KEY (id);

alter table public."entradas" add constraint "entradas_pkey" PRIMARY KEY (id);

alter table public."reportes_entrada" add constraint "reportes_entrada_pkey" PRIMARY KEY (id);

alter table public."saldos_puntos" add constraint "saldos_puntos_pkey" PRIMARY KEY (id);

alter table public."solicitudes_devolucion" add constraint "solicitudes_devolucion_pkey" PRIMARY KEY (id);

alter table public."devoluciones" add constraint "devoluciones_pkey" PRIMARY KEY (id);

alter table public."asignaciones_staff" add constraint "asignaciones_staff_pkey" PRIMARY KEY (id);

alter table public."recargas" add constraint "recargas_pkey" PRIMARY KEY (id);

alter table public."reportes_recarga" add constraint "reportes_recarga_pkey" PRIMARY KEY (id);

alter table public."registros_acceso" add constraint "registros_acceso_pkey" PRIMARY KEY (id);

alter table public."reportes_acceso" add constraint "reportes_acceso_pkey" PRIMARY KEY (id);

alter table public."lotes_qr_fisico" add constraint "lotes_qr_fisico_pkey" PRIMARY KEY (id);

alter table public."vinculos_qr_fisico" add constraint "vinculos_qr_fisico_pkey" PRIMARY KEY (id);

alter table public."negocios" add constraint "negocios_pkey" PRIMARY KEY (id);

alter table public."productos" add constraint "productos_pkey" PRIMARY KEY (id);

alter table public."ayudantes" add constraint "ayudantes_pkey" PRIMARY KEY (id);

alter table public."intentos_compra_prueba" add constraint "intentos_compra_prueba_pkey" PRIMARY KEY (usuario_id, solicitud_id);

alter table public."auditoria_accesos" add constraint "auditoria_accesos_pkey" PRIMARY KEY (id);

alter table public."negocios_eventos" add constraint "negocios_eventos_pkey" PRIMARY KEY (negocio_id, evento_id);

alter table public."devc_parametros" add constraint "devc_parametros_pkey" PRIMARY KEY (clave);

alter table public."ayudantes_altas_autorizadas" add constraint "ayudantes_altas_autorizadas_pkey" PRIMARY KEY (usuario_id);

alter table public."devb_conversion" add constraint "devb_conversion_pkey" PRIMARY KEY (evento_id);

alter table public."devb_movimientos" add constraint "devb_movimientos_pkey" PRIMARY KEY (id);

alter table public."pagos_entrada_qr" add constraint "pagos_entrada_qr_pkey" PRIMARY KEY (id);

alter table public."pagos_entrada_qr_lineas" add constraint "pagos_entrada_qr_lineas_pkey" PRIMARY KEY (id);

alter table public."usuarios" add constraint "usuarios_correo_key" UNIQUE (correo);

alter table public."entradas" add constraint "entradas_codigo_qr_key" UNIQUE (codigo_qr);

alter table public."saldos_puntos" add constraint "saldos_puntos_usuario_id_evento_id_key" UNIQUE (usuario_id, evento_id);

alter table public."asignaciones_staff" add constraint "asignaciones_staff_usuario_id_evento_id_rol_staff_key" UNIQUE (usuario_id, evento_id, rol_staff);

alter table public."vinculos_qr_fisico" add constraint "vinculos_qr_fisico_codigo_qr_key" UNIQUE (codigo_qr);

alter table public."ayudantes" add constraint "ayudantes_negocio_id_usuario_id_key" UNIQUE (negocio_id, usuario_id);

alter table public."devb_movimientos" add constraint "devb_movimientos_actor_id_solicitud_key" UNIQUE (actor_id, solicitud);

alter table public."pagos_entrada_qr" add constraint "pagos_entrada_qr_compra_id_key" UNIQUE (compra_id);

alter table public."pagos_entrada_qr_lineas" add constraint "pagos_entrada_qr_lineas_pago_id_ticket_ref_key" UNIQUE (pago_id, ticket_ref);

alter table public."tipos_ticket" add constraint "tipos_ticket_precio_check" CHECK ((precio >= (0)::numeric));

alter table public."tipos_ticket" add constraint "tipos_ticket_cantidad_disponible_check" CHECK ((cantidad_disponible >= 0));

alter table public."venta_items" add constraint "venta_items_cantidad_check" CHECK ((cantidad > 0));

alter table public."tipos_ticket" add constraint "tipos_ticket_limite_por_usuario_check" CHECK ((limite_por_usuario > 0));

alter table public."saldos_puntos" add constraint "saldos_puntos_saldo_check" CHECK ((saldo >= (0)::numeric));

alter table public."solicitudes_devolucion" add constraint "solicitudes_devolucion_monto_solicitado_check" CHECK ((monto_solicitado > (0)::numeric));

alter table public."recargas" add constraint "recargas_monto_check" CHECK ((monto > (0)::numeric));

alter table public."lotes_qr_fisico" add constraint "lotes_qr_fisico_cantidad_check" CHECK ((cantidad > 0));

alter table public."productos" add constraint "productos_precio_check" CHECK ((precio >= (0)::numeric));

alter table public."negocios_eventos" add constraint "negocios_eventos_contrato_check" CHECK ((contrato = 'reservas_conservadoras_v1'::text));

alter table public."saldos_puntos" add constraint "devd_saldo_cubre_reserva" CHECK (((reservado >= (0)::numeric) AND (saldo >= reservado) AND (saldo <> 'NaN'::numeric) AND (reservado <> 'NaN'::numeric)));

alter table public."ventas" add constraint "devd_confirmacion_completa" CHECK (((confirmada_en IS NULL) OR ((solicitud_id IS NOT NULL) AND (cobrador_id IS NOT NULL) AND (solicitud_payload IS NOT NULL) AND (respuesta IS NOT NULL) AND (negocio_nombre_historico IS NOT NULL) AND (entrada_id IS NOT NULL))));

alter table public."devc_parametros" add constraint "devc_parametros_valor_check" CHECK ((valor > 0));

alter table public."devb_conversion" add constraint "devb_conversion_bs_por_punto_check" CHECK (((bs_por_punto > (0)::numeric) AND (bs_por_punto < (100000000)::numeric) AND (bs_por_punto <> 'NaN'::numeric)));

alter table public."pagos_entrada_qr" add constraint "pagos_entrada_qr_cargos_check" CHECK ((cargos >= (0)::numeric));

alter table public."devb_conversion" add constraint "devb_conversion_acuerdo_check" CHECK (((length(btrim(acuerdo)) >= 5) AND (length(btrim(acuerdo)) <= 500)));

alter table public."recargas" add constraint "devb_recarga_nueva_valida" CHECK (((puntos IS NULL) OR ((puntos > (0)::numeric) AND (puntos <> 'NaN'::numeric) AND (monto <> 'NaN'::numeric) AND (tasa > (0)::numeric) AND (tasa <> 'NaN'::numeric))));

alter table public."devb_movimientos" add constraint "devb_movimientos_tipo_check" CHECK ((tipo = ANY (ARRAY['recarga'::text, 'ajuste'::text, 'presencial'::text, 'virtual'::text])));

alter table public."devb_movimientos" add constraint "devb_movimientos_check" CHECK (((saldo_despues = (saldo_antes + delta)) AND (saldo_despues >= (0)::numeric)));

alter table public."pagos_entrada_qr" add constraint "pagos_entrada_qr_subtotal_check" CHECK ((subtotal >= (0)::numeric));

alter table public."pagos_entrada_qr" add constraint "pagos_entrada_qr_total_check" CHECK ((total >= (0)::numeric));

alter table public."pagos_entrada_qr" add constraint "pagos_entrada_qr_estado_check" CHECK ((estado = ANY (ARRAY['pendiente'::text, 'confirmando'::text, 'confirmado'::text, 'cancelado'::text])));

alter table public."pagos_entrada_qr_lineas" add constraint "pagos_entrada_qr_lineas_precio_check" CHECK ((precio >= (0)::numeric));

alter table public."pagos_entrada_qr_lineas" add constraint "pagos_entrada_qr_lineas_cantidad_check" CHECK (((cantidad >= 1) AND (cantidad <= 10)));

alter table public."ayudantes" add constraint "ayudantes_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."ventas" add constraint "ventas_ayudante_id_fkey" FOREIGN KEY (ayudante_id) REFERENCES ayudantes(id);

alter table public."ventas" add constraint "ventas_negocio_id_fkey" FOREIGN KEY (negocio_id) REFERENCES negocios(id);

alter table public."ventas" add constraint "ventas_cliente_id_fkey" FOREIGN KEY (cliente_id) REFERENCES usuarios(id);

alter table public."usuarios" add constraint "usuarios_id_fkey" FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public."solicitudes_organizador" add constraint "solicitudes_organizador_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."solicitudes_organizador" add constraint "solicitudes_organizador_revisado_por_fkey" FOREIGN KEY (revisado_por) REFERENCES usuarios(id);

alter table public."eventos" add constraint "eventos_organizador_id_fkey" FOREIGN KEY (organizador_id) REFERENCES usuarios(id);

alter table public."eventos" add constraint "eventos_categoria_id_fkey" FOREIGN KEY (categoria_id) REFERENCES categorias_evento(id);

alter table public."ventas" add constraint "ventas_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id);

alter table public."venta_items" add constraint "venta_items_venta_id_fkey" FOREIGN KEY (venta_id) REFERENCES ventas(id) ON DELETE CASCADE;

alter table public."venta_items" add constraint "venta_items_producto_id_fkey" FOREIGN KEY (producto_id) REFERENCES productos(id);

alter table public."solicitudes_organizador" add constraint "solicitudes_organizador_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE CASCADE;

alter table public."tipos_ticket" add constraint "tipos_ticket_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE CASCADE;

alter table public."compras" add constraint "compras_comprador_id_fkey" FOREIGN KEY (comprador_id) REFERENCES usuarios(id);

alter table public."entradas" add constraint "entradas_compra_id_fkey" FOREIGN KEY (compra_id) REFERENCES compras(id) ON DELETE CASCADE;

alter table public."entradas" add constraint "entradas_tipo_ticket_id_fkey" FOREIGN KEY (tipo_ticket_id) REFERENCES tipos_ticket(id);

alter table public."entradas" add constraint "entradas_usuario_destino_id_fkey" FOREIGN KEY (usuario_destino_id) REFERENCES usuarios(id);

alter table public."reportes_entrada" add constraint "reportes_entrada_entrada_id_fkey" FOREIGN KEY (entrada_id) REFERENCES entradas(id) ON DELETE CASCADE;

alter table public."reportes_entrada" add constraint "reportes_entrada_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."saldos_puntos" add constraint "saldos_puntos_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."saldos_puntos" add constraint "saldos_puntos_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id);

alter table public."solicitudes_devolucion" add constraint "solicitudes_devolucion_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."solicitudes_devolucion" add constraint "solicitudes_devolucion_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id);

alter table public."devoluciones" add constraint "devoluciones_solicitud_id_fkey" FOREIGN KEY (solicitud_id) REFERENCES solicitudes_devolucion(id);

alter table public."devoluciones" add constraint "devoluciones_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."devoluciones" add constraint "devoluciones_encargado_id_fkey" FOREIGN KEY (encargado_id) REFERENCES usuarios(id);

alter table public."asignaciones_staff" add constraint "asignaciones_staff_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."asignaciones_staff" add constraint "asignaciones_staff_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id);

alter table public."recargas" add constraint "recargas_recargador_id_fkey" FOREIGN KEY (recargador_id) REFERENCES usuarios(id);

alter table public."recargas" add constraint "recargas_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."recargas" add constraint "recargas_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id);

alter table public."reportes_recarga" add constraint "reportes_recarga_recarga_id_fkey" FOREIGN KEY (recarga_id) REFERENCES recargas(id) ON DELETE CASCADE;

alter table public."reportes_recarga" add constraint "reportes_recarga_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."registros_acceso" add constraint "registros_acceso_supervisor_id_fkey" FOREIGN KEY (supervisor_id) REFERENCES usuarios(id);

alter table public."registros_acceso" add constraint "registros_acceso_entrada_id_fkey" FOREIGN KEY (entrada_id) REFERENCES entradas(id);

alter table public."reportes_acceso" add constraint "reportes_acceso_registro_acceso_id_fkey" FOREIGN KEY (registro_acceso_id) REFERENCES registros_acceso(id) ON DELETE CASCADE;

alter table public."reportes_acceso" add constraint "reportes_acceso_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."lotes_qr_fisico" add constraint "lotes_qr_fisico_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id);

alter table public."lotes_qr_fisico" add constraint "lotes_qr_fisico_generado_por_fkey" FOREIGN KEY (generado_por) REFERENCES usuarios(id);

alter table public."vinculos_qr_fisico" add constraint "vinculos_qr_fisico_lote_id_fkey" FOREIGN KEY (lote_id) REFERENCES lotes_qr_fisico(id);

alter table public."vinculos_qr_fisico" add constraint "vinculos_qr_fisico_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."negocios" add constraint "negocios_dueno_id_fkey" FOREIGN KEY (dueno_id) REFERENCES usuarios(id);

alter table public."productos" add constraint "productos_negocio_id_fkey" FOREIGN KEY (negocio_id) REFERENCES negocios(id) ON DELETE CASCADE;

alter table public."ayudantes" add constraint "ayudantes_negocio_id_fkey" FOREIGN KEY (negocio_id) REFERENCES negocios(id) ON DELETE CASCADE;

alter table public."vinculos_qr_fisico" add constraint "vinculos_qr_fisico_entrada_id_fkey" FOREIGN KEY (entrada_id) REFERENCES entradas(id);

alter table public."intentos_compra_prueba" add constraint "intentos_compra_prueba_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."auditoria_accesos" add constraint "auditoria_accesos_registro_id_fkey" FOREIGN KEY (registro_id) REFERENCES registros_acceso(id);

alter table public."auditoria_accesos" add constraint "auditoria_accesos_actor_id_fkey" FOREIGN KEY (actor_id) REFERENCES usuarios(id);

alter table public."negocios_eventos" add constraint "negocios_eventos_negocio_id_fkey" FOREIGN KEY (negocio_id) REFERENCES negocios(id);

alter table public."negocios_eventos" add constraint "negocios_eventos_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id);

alter table public."ventas" add constraint "ventas_entrada_id_fkey" FOREIGN KEY (entrada_id) REFERENCES entradas(id);

alter table public."ventas" add constraint "ventas_cobrador_id_fkey" FOREIGN KEY (cobrador_id) REFERENCES usuarios(id);

alter table public."ayudantes_altas_autorizadas" add constraint "ayudantes_altas_autorizadas_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE;

alter table public."ayudantes_altas_autorizadas" add constraint "ayudantes_altas_autorizadas_dueno_id_fkey" FOREIGN KEY (dueno_id) REFERENCES usuarios(id) ON DELETE CASCADE;

alter table public."devb_conversion" add constraint "devb_conversion_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE CASCADE;

alter table public."devoluciones" add constraint "devoluciones_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id);

alter table public."devb_movimientos" add constraint "devb_movimientos_actor_id_fkey" FOREIGN KEY (actor_id) REFERENCES usuarios(id);

alter table public."devb_movimientos" add constraint "devb_movimientos_usuario_id_fkey" FOREIGN KEY (usuario_id) REFERENCES usuarios(id);

alter table public."devb_movimientos" add constraint "devb_movimientos_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id);

alter table public."devb_movimientos" add constraint "devb_movimientos_recarga_id_fkey" FOREIGN KEY (recarga_id) REFERENCES recargas(id);

alter table public."devb_movimientos" add constraint "devb_movimientos_devolucion_id_fkey" FOREIGN KEY (devolucion_id) REFERENCES devoluciones(id);

alter table public."pagos_entrada_qr" add constraint "pagos_entrada_qr_comprador_id_fkey" FOREIGN KEY (comprador_id) REFERENCES usuarios(id);

alter table public."pagos_entrada_qr" add constraint "pagos_entrada_qr_destino_id_fkey" FOREIGN KEY (destino_id) REFERENCES usuarios(id);

alter table public."pagos_entrada_qr" add constraint "pagos_entrada_qr_evento_id_fkey" FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE SET NULL;

alter table public."pagos_entrada_qr" add constraint "pagos_entrada_qr_compra_id_fkey" FOREIGN KEY (compra_id) REFERENCES compras(id);

alter table public."pagos_entrada_qr_lineas" add constraint "pagos_entrada_qr_lineas_pago_id_fkey" FOREIGN KEY (pago_id) REFERENCES pagos_entrada_qr(id) ON DELETE CASCADE;

alter table public."pagos_entrada_qr_lineas" add constraint "pagos_entrada_qr_lineas_ticket_id_fkey" FOREIGN KEY (ticket_id) REFERENCES tipos_ticket(id) ON DELETE SET NULL;

CREATE OR REPLACE FUNCTION public.devb_archivo(p_ruta text, p_evento integer, p_solicitud uuid, p_tipo text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(p_ruta ~ ('^'||auth.uid()::text||'/'||p_evento::text||'/'||p_solicitud::text||'/'||p_tipo||'\.(png|jpg|webp)$')
    and exists(select 1 from storage.objects where bucket_id='devb-evidencias' and name=p_ruta),false);
$function$
;

CREATE OR REPLACE FUNCTION public.cancelar_solicitud_devolucion(p_solicitud integer)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_s public.solicitudes_devolucion%rowtype;
begin
  if not exists(select 1 from public.usuarios where id=auth.uid() and activo) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  select * into v_s from public.solicitudes_devolucion where id=p_solicitud and usuario_id=auth.uid() for update;
  if not found then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if v_s.cancelada_en is not null then return; end if;
  if v_s.estado<>'en_revision' then raise exception 'SOLICITUD_YA_PROCESADA'; end if;
  update public.solicitudes_devolucion set estado='rechazada',cancelada_en=now() where id=p_solicitud;
end $function$
;

CREATE OR REPLACE FUNCTION public.devb_inmutable()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin raise exception 'HISTORICO_FINANCIERO_INMUTABLE'; end $function$
;

CREATE OR REPLACE FUNCTION public.devb_exigir_staff(p_evento integer, p_rol text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_rol text;
begin
  if current_setting('transaction_isolation')<>'read committed' then raise exception 'AISLAMIENTO_NO_SOPORTADO'; end if;
  select rol::text into v_rol from public.usuarios where id=auth.uid() and activo for share;
  if v_rol is null or (v_rol<>p_rol and v_rol<>'admin') then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if v_rol<>'admin' then
    perform id from public.asignaciones_staff where usuario_id=auth.uid() and evento_id=p_evento and rol_staff::text=p_rol for share;
    if not found then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  end if;
  perform id from public.eventos where id=p_evento for share;
  if not found then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
end $function$
;

CREATE OR REPLACE FUNCTION public.devb_identidad_bloqueada(p_codigo text, p_evento integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_inicial jsonb; v_actual jsonb;
begin
  v_inicial:=public.identificar_qr(p_codigo,p_evento);
  -- Orden común con A/D: compra -> tipo ticket -> entrada -> manilla -> usuario -> saldo.
  perform c.id from public.compras c join public.entradas e on e.compra_id=c.id where e.id=(v_inicial->>'entradaId')::integer for share of c;
  perform t.id from public.tipos_ticket t join public.entradas e on e.tipo_ticket_id=t.id where e.id=(v_inicial->>'entradaId')::integer for share of t;
  perform id from public.entradas where id=(v_inicial->>'entradaId')::integer for share;
  perform id from public.vinculos_qr_fisico where codigo_qr=p_codigo for share;
  perform id from public.usuarios where id=(v_inicial->>'usuarioId')::uuid and activo for share;
  if not found then raise exception 'IDENTIFICACION_INVALIDA'; end if;
  v_actual:=public.identificar_qr(p_codigo,p_evento);
  if v_actual->'usuarioId' is distinct from v_inicial->'usuarioId' or v_actual->'entradaId' is distinct from v_inicial->'entradaId'
    or (v_actual->>'identificacionValida')::boolean is distinct from true then raise exception 'IDENTIFICACION_INVALIDA'; end if;
  return v_actual;
end $function$
;

CREATE OR REPLACE FUNCTION public.devb_reintento(p_solicitud uuid, p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_op public.devb_movimientos%rowtype;
begin
  if p_solicitud is null then raise exception 'DATOS_INVALIDOS'; end if;
  perform pg_advisory_xact_lock(hashtextextended('devb:'||auth.uid()::text||':'||p_solicitud::text,0));
  select * into v_op from public.devb_movimientos where actor_id=auth.uid() and solicitud=p_solicitud;
  if found then
    if v_op.payload is distinct from p_payload then raise exception 'SOLICITUD_REUTILIZADA'; end if;
    return v_op.respuesta;
  end if;
  return null;
end $function$
;

CREATE OR REPLACE FUNCTION public.devb_tasa(p_evento integer)
 RETURNS numeric
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_tasa numeric;
begin
  select bs_por_punto into v_tasa from public.devb_conversion where evento_id=p_evento for share;
  if not found then raise exception 'CONVERSION_NO_CONFIGURADA'; end if;
  return v_tasa;
end $function$
;

CREATE OR REPLACE FUNCTION public.devb_eventos(p_rol text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_result jsonb;
begin
  if p_rol not in ('recargador','devolucion') or not exists(select 1 from public.usuarios where id=auth.uid() and activo and (rol::text=p_rol or rol='admin')) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  select coalesce(jsonb_agg(jsonb_build_object('id',e.id,'titulo',e.titulo,'tasa',c.bs_por_punto::text) order by e.id desc),'[]') into v_result
  from public.eventos e left join public.devb_conversion c on c.evento_id=e.id
  where public.qpass_autorizado_evento(e.id,array[p_rol]);
  return v_result;
end $function$
;

CREATE OR REPLACE FUNCTION public.consultar_saldo_staff(p_evento integer, p_codigo text, p_rol text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_i jsonb; v_result jsonb;
begin
  if p_rol not in ('recargador','devolucion') or p_rol is null then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  perform public.devb_exigir_staff(p_evento,p_rol);
  v_i:=public.identificar_qr(p_codigo,p_evento);
  if (v_i->>'identificacionValida')::boolean is distinct from true then raise exception 'IDENTIFICACION_INVALIDA'; end if;
  select jsonb_build_object('nombre',v_i->>'nombre','entradaId',v_i->'entradaId','saldo',coalesce(s.saldo,0)::text,
    'reservado',coalesce(s.reservado,0)::text,'disponible',coalesce(s.saldo-s.reservado,0)::text) into v_result
  from (values(1)) x(n) left join public.saldos_puntos s on s.usuario_id=(v_i->>'usuarioId')::uuid and s.evento_id=p_evento;
  return v_result;
end $function$
;

CREATE OR REPLACE FUNCTION public.registrar_recarga(p_evento integer, p_codigo text, p_monto numeric, p_solicitud uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_payload jsonb; v_r jsonb; v_i jsonb; v_tasa numeric; v_puntos numeric; v_s public.saldos_puntos%rowtype; v_id integer;
begin
  perform public.devb_exigir_staff(p_evento,'recargador');
  if p_monto is null or p_monto<=0 or p_monto>99999999.99 or p_monto='NaN'::numeric or p_monto<>round(p_monto,2)
    or p_codigo is null or length(p_codigo) not between 1 and 255 then raise exception 'DATOS_INVALIDOS'; end if;
  v_payload:=jsonb_build_object('tipo','recarga','evento',p_evento,'monto',p_monto,'qr',encode(sha256(convert_to(p_codigo,'UTF8')),'hex'));
  v_r:=public.devb_reintento(p_solicitud,v_payload); if v_r is not null then return v_r; end if;
  if not exists(select 1 from public.eventos where id=p_evento and estado='publicado' and (fecha_fin is null or fecha_fin>=now())) then raise exception 'EVENTO_NO_DISPONIBLE'; end if;
  v_tasa:=public.devb_tasa(p_evento); v_puntos:=p_monto/v_tasa;
  if v_puntos<>round(v_puntos,2) or v_puntos>99999999.99 or v_puntos<=0 then raise exception 'CONVERSION_INEXACTA'; end if;
  v_i:=public.devb_identidad_bloqueada(p_codigo,p_evento);
  insert into public.saldos_puntos(usuario_id,evento_id,saldo) values((v_i->>'usuarioId')::uuid,p_evento,0) on conflict(usuario_id,evento_id) do nothing;
  select * into v_s from public.saldos_puntos where usuario_id=(v_i->>'usuarioId')::uuid and evento_id=p_evento for update;
  if v_s.saldo+v_puntos>99999999.99 then raise exception 'SALDO_FUERA_DE_RANGO'; end if;
  insert into public.recargas(recargador_id,usuario_id,evento_id,monto,puntos,tasa) values(auth.uid(),v_s.usuario_id,p_evento,p_monto,v_puntos,v_tasa) returning id into v_id;
  update public.saldos_puntos set saldo=saldo+v_puntos where id=v_s.id;
  v_r:=jsonb_build_object('id',v_id,'referencia','QR-'||v_id,'puntos',v_puntos::numeric(10,2)::text,'importe',p_monto::numeric(10,2)::text,'saldo',(v_s.saldo+v_puntos)::numeric(10,2)::text,'simulada',true);
  insert into public.devb_movimientos(actor_id,usuario_id,evento_id,tipo,solicitud,payload,respuesta,delta,saldo_antes,saldo_despues,recarga_id)
  values(auth.uid(),v_s.usuario_id,p_evento,'recarga',p_solicitud,v_payload,v_r,v_puntos,v_s.saldo,v_s.saldo+v_puntos,v_id);
  return v_r;
end $function$
;

CREATE OR REPLACE FUNCTION public.ajustar_recarga(p_recarga integer, p_monto_correcto numeric, p_motivo text, p_solicitud uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_c public.recargas%rowtype; v_s public.saldos_puntos%rowtype; v_delta numeric; v_actual numeric; v_nuevo numeric; v_payload jsonb; v_r jsonb;
begin
  select * into v_c from public.recargas where id=p_recarga;
  if not found then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  perform public.devb_exigir_staff(v_c.evento_id,'recargador');
  if v_c.recargador_id<>auth.uid() and not public.es_admin() then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if p_monto_correcto is null or p_monto_correcto<0 or p_monto_correcto>99999999.99 or p_monto_correcto='NaN'::numeric or p_monto_correcto<>round(p_monto_correcto,2)
    or p_motivo is null or length(btrim(p_motivo)) not between 5 and 500 then raise exception 'DATOS_INVALIDOS'; end if;
  v_payload:=jsonb_build_object('tipo','ajuste','recarga',p_recarga,'monto',p_monto_correcto,'motivo',btrim(p_motivo));
  v_r:=public.devb_reintento(p_solicitud,v_payload); if v_r is not null then return v_r; end if;
  perform id from public.usuarios where id=v_c.usuario_id and activo for share;
  if not found then raise exception 'CUENTA_INACTIVA'; end if;
  perform id from public.recargas where id=p_recarga for update;
  if v_c.puntos is null or v_c.tasa is null then raise exception 'RECARGA_HEREDADA_SIN_TASA'; end if;
  v_nuevo:=p_monto_correcto/v_c.tasa;
  if v_nuevo<>round(v_nuevo,2) or v_nuevo>99999999.99 then raise exception 'CONVERSION_INEXACTA'; end if;
  select v_c.puntos+coalesce(sum(delta),0) into v_actual from public.devb_movimientos where recarga_id=p_recarga and tipo='ajuste';
  v_delta:=v_nuevo-v_actual;
  select * into v_s from public.saldos_puntos where usuario_id=v_c.usuario_id and evento_id=v_c.evento_id for update;
  if not found or v_s.saldo+v_delta<v_s.reservado then raise exception 'SALDO_CONSUMIDO_O_RESERVADO'; end if;
  if v_s.saldo+v_delta>99999999.99 then raise exception 'SALDO_FUERA_DE_RANGO'; end if;
  update public.saldos_puntos set saldo=saldo+v_delta where id=v_s.id;
  v_r:=jsonb_build_object('id',p_recarga,'referencia','AJ-'||p_recarga,'puntos',v_delta::numeric(10,2)::text,'importe',p_monto_correcto::numeric(10,2)::text,'saldo',(v_s.saldo+v_delta)::numeric(10,2)::text,'simulada',true);
  insert into public.devb_movimientos(actor_id,usuario_id,evento_id,tipo,solicitud,payload,respuesta,delta,saldo_antes,saldo_despues,recarga_id)
  values(auth.uid(),v_c.usuario_id,v_c.evento_id,'ajuste',p_solicitud,v_payload,v_r,v_delta,v_s.saldo,v_s.saldo+v_delta,p_recarga);
  return v_r;
end $function$
;

CREATE OR REPLACE FUNCTION public.reportar_recarga(p_recarga integer, p_descripcion text, p_solicitud uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_c public.recargas%rowtype; v_id integer; v_previa public.reportes_recarga%rowtype;
begin
  select * into v_c from public.recargas where id=p_recarga;
  if not found then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  perform public.devb_exigir_staff(v_c.evento_id,'recargador');
  if v_c.recargador_id<>auth.uid() and not public.es_admin() then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if p_solicitud is null or p_descripcion is null or length(btrim(p_descripcion)) not between 5 and 2000 then raise exception 'DATOS_INVALIDOS'; end if;
  perform pg_advisory_xact_lock(hashtextextended('devb-reporte:'||auth.uid()::text||p_solicitud::text,0));
  select * into v_previa from public.reportes_recarga where usuario_id=auth.uid() and solicitud_id=p_solicitud;
  if found then
    if v_previa.recarga_id<>p_recarga or v_previa.descripcion<>btrim(p_descripcion) then raise exception 'SOLICITUD_REUTILIZADA'; end if;
    return v_previa.id;
  end if;
  insert into public.reportes_recarga(recarga_id,usuario_id,descripcion,solicitud_id) values(p_recarga,auth.uid(),btrim(p_descripcion),p_solicitud) returning id into v_id;
  return v_id;
end $function$
;

CREATE OR REPLACE FUNCTION public.registrar_devolucion(p_evento integer, p_codigo text, p_puntos numeric, p_comprobante text, p_foto text, p_solicitud uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_payload jsonb; v_r jsonb; v_i jsonb; v_s public.saldos_puntos%rowtype; v_tasa numeric; v_bs numeric; v_id integer;
begin
  perform public.devb_exigir_staff(p_evento,'devolucion');
  if p_puntos is null or p_puntos<=0 or p_puntos>99999999.99 or p_puntos='NaN'::numeric or p_puntos<>round(p_puntos,2)
    or p_codigo is null or length(p_codigo) not between 1 and 255 then raise exception 'DATOS_INVALIDOS'; end if;
  v_payload:=jsonb_build_object('tipo','presencial','evento',p_evento,'puntos',p_puntos,'qr',encode(sha256(convert_to(p_codigo,'UTF8')),'hex'),'comprobante',p_comprobante,'foto',p_foto);
  v_r:=public.devb_reintento(p_solicitud,v_payload); if v_r is not null then return v_r; end if;
  if not public.devb_archivo(p_comprobante,p_evento,p_solicitud,'comprobante') or not public.devb_archivo(p_foto,p_evento,p_solicitud,'foto') then raise exception 'EVIDENCIA_INVALIDA'; end if;
  v_tasa:=public.devb_tasa(p_evento); v_bs:=p_puntos*v_tasa;
  if v_bs<>round(v_bs,2) or v_bs>99999999.99 then raise exception 'CONVERSION_INEXACTA'; end if;
  v_i:=public.devb_identidad_bloqueada(p_codigo,p_evento);
  select * into v_s from public.saldos_puntos where usuario_id=(v_i->>'usuarioId')::uuid and evento_id=p_evento for update;
  if not found or v_s.saldo-v_s.reservado<p_puntos then raise exception 'SALDO_INSUFICIENTE'; end if;
  insert into public.devoluciones(usuario_id,encargado_id,evento_id,monto,importe_simulado,tasa,comprobante_url,foto_usuario_url)
  values(v_s.usuario_id,auth.uid(),p_evento,p_puntos,v_bs,v_tasa,p_comprobante,p_foto) returning id into v_id;
  update public.saldos_puntos set saldo=saldo-p_puntos where id=v_s.id;
  v_r:=jsonb_build_object('id',v_id,'referencia','QD-'||v_id,'puntos',p_puntos::numeric(10,2)::text,'importe',v_bs::numeric(10,2)::text,'saldo',(v_s.saldo-p_puntos)::numeric(10,2)::text,'simulada',true);
  insert into public.devb_movimientos(actor_id,usuario_id,evento_id,tipo,solicitud,payload,respuesta,delta,saldo_antes,saldo_despues,devolucion_id)
  values(auth.uid(),v_s.usuario_id,p_evento,'presencial',p_solicitud,v_payload,v_r,-p_puntos,v_s.saldo,v_s.saldo-p_puntos,v_id);
  return v_r;
end $function$
;

CREATE OR REPLACE FUNCTION public.liquidar_solicitud_devolucion(p_solicitud integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_sol public.solicitudes_devolucion%rowtype; v_s public.saldos_puntos%rowtype; v_tasa numeric; v_bs numeric; v_id integer; v_r jsonb; v_clave uuid;
begin
  select * into v_sol from public.solicitudes_devolucion where id=p_solicitud;
  if not found then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  perform public.devb_exigir_staff(v_sol.evento_id,'devolucion');
  perform id from public.usuarios where id=v_sol.usuario_id and activo for share;
  if not found then raise exception 'CUENTA_INACTIVA'; end if;
  select * into v_sol from public.solicitudes_devolucion where id=p_solicitud for update;
  if v_sol.liquidada_en is not null then
    select m.respuesta into v_r from public.devb_movimientos m join public.devoluciones d on d.id=m.devolucion_id where d.solicitud_id=p_solicitud;
    if v_r is null then raise exception 'LIQUIDACION_INCONSISTENTE'; end if;
    return v_r;
  end if;
  if v_sol.estado not in ('en_revision','aprobada') then raise exception 'SOLICITUD_YA_PROCESADA'; end if;
  v_tasa:=public.devb_tasa(v_sol.evento_id); v_bs:=v_sol.monto_solicitado*v_tasa;
  if v_bs<>round(v_bs,2) or v_bs>99999999.99 then raise exception 'CONVERSION_INEXACTA'; end if;
  select * into v_s from public.saldos_puntos where usuario_id=v_sol.usuario_id and evento_id=v_sol.evento_id for update;
  if not found or v_s.reservado<v_sol.monto_solicitado or v_s.saldo<v_sol.monto_solicitado then raise exception 'RESERVA_INCONSISTENTE'; end if;
  -- Trigger D extendido libera primero; débito e histórico pertenecen al mismo commit.
  update public.solicitudes_devolucion set estado='aprobada',liquidada_en=now() where id=p_solicitud;
  update public.saldos_puntos set saldo=saldo-v_sol.monto_solicitado where id=v_s.id;
  insert into public.devoluciones(solicitud_id,usuario_id,encargado_id,evento_id,monto,importe_simulado,tasa,comprobante_url)
  values(p_solicitud,v_sol.usuario_id,auth.uid(),v_sol.evento_id,v_sol.monto_solicitado,v_bs,v_tasa,'SIMULADO-SOL-'||p_solicitud) returning id into v_id;
  v_r:=jsonb_build_object('id',v_id,'referencia','QD-'||v_id,'puntos',v_sol.monto_solicitado::text,'importe',v_bs::numeric(10,2)::text,'saldo',(v_s.saldo-v_sol.monto_solicitado)::numeric(10,2)::text,'simulada',true);
  v_clave:=gen_random_uuid();
  insert into public.devb_movimientos(actor_id,usuario_id,evento_id,tipo,solicitud,payload,respuesta,delta,saldo_antes,saldo_despues,devolucion_id)
  values(auth.uid(),v_sol.usuario_id,v_sol.evento_id,'virtual',v_clave,jsonb_build_object('solicitud',p_solicitud),v_r,-v_sol.monto_solicitado,v_s.saldo,v_s.saldo-v_sol.monto_solicitado,v_id);
  return v_r;
end $function$
;

CREATE OR REPLACE FUNCTION public.consultar_mis_saldos()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_r jsonb;
begin
  if not exists(select 1 from public.usuarios where id=auth.uid() and activo) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  select coalesce(jsonb_agg(jsonb_build_object('eventoId',s.evento_id,'evento',e.titulo,'saldo',s.saldo::text,'reservado',s.reservado::text,'disponible',(s.saldo-s.reservado)::text) order by s.evento_id desc),'[]') into v_r
  from public.saldos_puntos s join public.eventos e on e.id=s.evento_id where s.usuario_id=auth.uid();
  return v_r;
end $function$
;

CREATE OR REPLACE FUNCTION public.consultar_ticket_extraviado(p_codigo text, p_evento integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_id integer; v_r jsonb;
begin
  if not exists(select 1 from public.usuarios where id=auth.uid() and activo) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if p_codigo is null or length(p_codigo) not between 1 and 255 then raise exception 'DATOS_INVALIDOS'; end if;
  select en.id,jsonb_build_object('entradaId',en.id,'evento',e.titulo,'estado',en.estado,'propio',v.usuario_id=auth.uid()) into v_id,v_r
  from public.vinculos_qr_fisico v join public.lotes_qr_fisico l on l.id=v.lote_id join public.entradas en on en.id=v.entrada_id
  join public.tipos_ticket t on t.id=en.tipo_ticket_id join public.eventos e on e.id=t.evento_id
  where v.codigo_qr=p_codigo and l.evento_id=p_evento and t.evento_id=p_evento and v.usuario_id=en.usuario_destino_id
    and (v.usuario_id=auth.uid() or public.qpass_autorizado_evento(p_evento,array['supervisor','recargador','devolucion']));
  if v_id is null then return null; end if;
  if (v_r->>'propio')::boolean then return v_r; end if;
  -- Staff ve solo nombre/entrada/evento/estado: sin CI, correo, UUID ni QR bancario.
  return v_r||jsonb_build_object('nombre',(select u.nombre from public.entradas en join public.usuarios u on u.id=en.usuario_destino_id where en.id=v_id));
end $function$
;

CREATE OR REPLACE FUNCTION public.historial_recargas(p_evento integer, p_antes integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_r jsonb;
begin
  perform public.devb_exigir_staff(p_evento,'recargador');
  select coalesce(jsonb_agg(x.dato order by x.id desc),'[]') into v_r from (
    select r.id,jsonb_build_object('id',r.id,'nombre',u.nombre,'monto',r.monto::text,'puntos',r.puntos::text,'fecha',r.creado_en,
      'ajustes',coalesce((select jsonb_agg(jsonb_build_object('delta',m.delta::text,'motivo',m.payload->>'motivo','fecha',m.creado_en) order by m.id) from public.devb_movimientos m where m.recarga_id=r.id and m.tipo='ajuste'),'[]')) dato
    from public.recargas r join public.usuarios u on u.id=r.usuario_id
    where r.evento_id=p_evento and r.recargador_id=auth.uid() and (p_antes is null or r.id<p_antes) order by r.id desc limit 25
  ) x;
  return v_r;
end $function$
;

CREATE OR REPLACE FUNCTION public.mis_reportes_recarga(p_antes integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_r jsonb;
begin
  if not exists(select 1 from public.usuarios where id=auth.uid() and activo and rol in ('recargador','admin')) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  select coalesce(jsonb_agg(x.dato order by x.id desc),'[]') into v_r from (
    select rr.id,jsonb_build_object('id',rr.id,'recargaId',rr.recarga_id,'descripcion',rr.descripcion,'estado',rr.estado,'fecha',rr.creado_en) dato
    from public.reportes_recarga rr join public.recargas r on r.id=rr.recarga_id where rr.usuario_id=auth.uid()
    and public.qpass_autorizado_evento(r.evento_id,array['recargador']) and (p_antes is null or rr.id<p_antes) order by rr.id desc limit 100
  ) x;
  return v_r;
end $function$
;

CREATE OR REPLACE FUNCTION public.historial_devoluciones(p_evento integer, p_antes integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_r jsonb;
begin
  perform public.devb_exigir_staff(p_evento,'devolucion');
  select coalesce(jsonb_agg(x.dato order by x.id desc),'[]') into v_r from (
    select d.id,jsonb_build_object('id',d.id,'nombre',u.nombre,'puntos',d.monto::text,'importe',d.importe_simulado::text,'fecha',d.procesado_en,'virtual',d.solicitud_id is not null,
      'comprobante',case when d.solicitud_id is null then d.comprobante_url else null end,'foto',d.foto_usuario_url) dato
    from public.devoluciones d join public.usuarios u on u.id=d.usuario_id
    where d.encargado_id=auth.uid() and coalesce(d.evento_id,(select s.evento_id from public.solicitudes_devolucion s where s.id=d.solicitud_id))=p_evento
    and (p_antes is null or d.id<p_antes) order by d.id desc limit 25
  ) x;
  return v_r;
end $function$
;

CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
  INSERT INTO public.usuarios (id, nombre, carnet_identidad, correo)
  VALUES (
    NEW.id,
    NEW.raw_user_meta_data->>'nombre',
    NEW.raw_user_meta_data->>'carnet_identidad',
    NEW.email
  );
  RETURN NEW;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.qpass_cliente_activo()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists(select 1 from public.usuarios where id=auth.uid() and activo and rol='cliente');
$function$
;

CREATE OR REPLACE FUNCTION public.qpass_qr_reservados(p_ticket integer, p_excluir uuid DEFAULT NULL::uuid)
 RETURNS integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(sum(l.cantidad),0)::integer from public.pagos_entrada_qr_lineas l
  join public.pagos_entrada_qr p on p.id=l.pago_id
  where l.ticket_id=p_ticket and p.estado='pendiente' and p.vence_en>now()
    and (p_excluir is null or p.id<>p_excluir);
$function$
;

CREATE OR REPLACE FUNCTION public.qpass_qr_proteger_cupo()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare n integer;
begin
  n:=public.qpass_qr_reservados(old.id);
  if (tg_op='DELETE' and n>0) or (tg_op='UPDATE' and new.cantidad_disponible<n) then
    raise exception 'CUPO_RESERVADO' using hint='Hay clientes pagando. Espera a que terminen o venza su reserva.';
  end if;
  if tg_op='DELETE' then return old; end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.qpass_qr_dto(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
 select jsonb_build_object('id',p.id,'estado',case when p.estado='pendiente' and p.vence_en<=now() then 'vencido' else p.estado end,
 'subtotal',p.subtotal,'cargos',p.cargos,'total',p.total,'venceEn',p.vence_en,'compraId',p.compra_id::text,
 'lineas',(select jsonb_agg(jsonb_build_object('nombre',l.nombre,'cantidad',l.cantidad,'precio',l.precio) order by l.ticket_ref)
   from public.pagos_entrada_qr_lineas l where l.pago_id=p.id))
 from public.pagos_entrada_qr p where p.id=p_id;
$function$
;

CREATE OR REPLACE FUNCTION public.comprar_entradas(p_evento_id text, p_lineas jsonb, p_correo_destino text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  -- ─── ZONA EDITABLE: reglas de negocio ──────────────────────────
  c_tasa_cargos    constant numeric := 0.07; -- 7 % (mantener igual que lib/compras/calculo.ts)
  c_max_lineas     constant int     := 10;   -- tipos de ticket distintos por compra
  c_max_por_linea  constant int     := 10;   -- entradas por tipo en una compra
  -- ───────────────────────────────────────────────────────────────

  v_uid              uuid := auth.uid();
  v_correo           text := lower(btrim(coalesce(p_correo_destino, '')));
  v_destino_id       uuid;
  v_destino_nombre   text;
  v_evento_id        public.eventos.id%type;
  v_compra_id        public.compras.id%type;
  v_linea            record;
  v_ticket           record;
  v_ya_comprados     int;
  v_subtotal         numeric := 0;
  v_cargos           numeric;
  v_total            numeric;
  v_n_entradas       int := 0;
  v_i                int;
begin
  -- 1) Debe haber sesión. comprador_id SIEMPRE es auth.uid(), nunca un parámetro.
  if v_uid is null then
    raise exception 'NO_AUTH';
  end if;

  -- 2) El evento debe estar publicado y no haber pasado.
  select e.id into v_evento_id
  from public.eventos e
  where e.id::text = p_evento_id
    and e.estado = 'publicado'
    and (e.fecha_fin is null or e.fecha_fin > now());
  if not found then
    raise exception 'EVENTO_NO_DISPONIBLE';
  end if;

  -- 3) Validar las líneas (el JSON viene del navegador: no se confía).
  if p_lineas is null
     or jsonb_typeof(p_lineas) <> 'array'
     or jsonb_array_length(p_lineas) not between 1 and c_max_lineas then
    raise exception 'LINEAS_INVALIDAS';
  end if;

  if exists (
    select 1
    from jsonb_array_elements(p_lineas) l
    where jsonb_typeof(l -> 'tipo_ticket_id') is distinct from 'string'
       or jsonb_typeof(l -> 'cantidad') is distinct from 'number'
       or case when (l ->> 'cantidad') ~ '^[0-9]{1,3}$'
               then (l ->> 'cantidad')::int
               else 0
          end not between 1 and c_max_por_linea
  ) then
    raise exception 'LINEAS_INVALIDAS';
  end if;

  if (select count(distinct l ->> 'tipo_ticket_id') from jsonb_array_elements(p_lineas) l)
     <> jsonb_array_length(p_lineas) then
    raise exception 'LINEAS_INVALIDAS'; -- mismo tipo repetido
  end if;

  -- 4) Destinatario: para mí, o buscar su UUID por correo.
  if v_correo = '' then
    v_destino_id := v_uid;
  else
    if length(v_correo) > 254 or v_correo !~ '^[^@\s]+@[^@\s]+$' then
      raise exception 'CORREO_INVALIDO';
    end if;

    select u.id, u.nombre into v_destino_id, v_destino_nombre
    from public.usuarios u
    where lower(u.correo) = v_correo
    limit 1;

    if not found then
      raise exception 'DESTINATARIO_NO_REGISTRADO';
    end if;
    if v_destino_id = v_uid then
      raise exception 'DESTINATARIO_ES_COMPRADOR';
    end if;
  end if;

  -- 5) Crear la compra en "pendiente" (los totales se fijan al final).
  insert into public.compras (comprador_id, subtotal, cargos_servicio, total, estado_pago)
  values (v_uid, 0, 0, 0, 'pendiente')
  returning id into v_compra_id;

  -- 6) Por cada tipo de ticket: descuento ATÓMICO de cupo + una fila por entrada.
  --    Se recorren ordenadas por id para que dos compras simultáneas bloqueen
  --    las filas en el mismo orden (evita deadlocks).
  for v_linea in
    select l ->> 'tipo_ticket_id' as tipo_id,
           (l ->> 'cantidad')::int as cantidad
    from jsonb_array_elements(p_lineas) l
    order by 1
  loop
    -- UPDATE ... WHERE cantidad_disponible >= cantidad: si dos compras compiten
    -- por el último cupo, la segunda espera el lock y NO encuentra fila.
    update public.tipos_ticket t
       set cantidad_disponible = t.cantidad_disponible - v_linea.cantidad
     where t.id::text = v_linea.tipo_id
       and t.evento_id = v_evento_id
       and t.cantidad_disponible >= v_linea.cantidad
    returning t.id, t.nombre, t.precio, t.limite_por_usuario
      into v_ticket;

    if not found then
      select t.nombre into v_ticket
      from public.tipos_ticket t
      where t.id::text = v_linea.tipo_id and t.evento_id = v_evento_id;

      if found then
        raise exception 'SIN_CUPO' using detail = v_ticket.nombre;
      end if;
      raise exception 'TIPO_INVALIDO';
    end if;

    -- Límite por usuario (cuenta lo que ya compró; ya tenemos el lock de la fila,
    -- así que dos compras del mismo usuario no pueden saltarse el límite).
    if v_ticket.limite_por_usuario is not null then
      select count(*) into v_ya_comprados
      from public.entradas e
      join public.compras c on c.id = e.compra_id
      where c.comprador_id = v_uid
        and e.tipo_ticket_id = v_ticket.id
        and e.estado <> 'anulada'
        and c.estado_pago <> 'fallido';

      if v_ya_comprados + v_linea.cantidad > v_ticket.limite_por_usuario then
        raise exception 'LIMITE_EXCEDIDO'
          using detail = v_ticket.nombre,
                hint   = greatest(v_ticket.limite_por_usuario - v_ya_comprados, 0)::text;
      end if;
    end if;

    -- Una fila en "entradas" por cada ticket, con su propio codigo_qr único
    -- (122 bits aleatorios: no adivinable; el índice único es la red de seguridad).
    for v_i in 1..v_linea.cantidad loop
      insert into public.entradas (compra_id, tipo_ticket_id, usuario_destino_id, codigo_qr, estado)
      values (
        v_compra_id,
        v_ticket.id,
        v_destino_id,
        'QP-' || upper(replace(gen_random_uuid()::text, '-', '')),
        'activa'
      );
    end loop;

    -- El precio sale de la BD, jamás del navegador.
    v_subtotal   := v_subtotal + v_ticket.precio * v_linea.cantidad;
    v_n_entradas := v_n_entradas + v_linea.cantidad;
  end loop;

  -- 7) Totales + PAGO SIMULADO.
  --    ▼▼▼ Cuando exista la pasarela real, reemplaza este bloque: aquí se
  --    cobraría y, según el resultado, 'confirmado' o 'fallido'. ▼▼▼
  v_cargos := round(v_subtotal * c_tasa_cargos, 2);
  v_total  := v_subtotal + v_cargos;

  update public.compras
     set subtotal        = v_subtotal,
         cargos_servicio = v_cargos,
         total           = v_total,
         estado_pago     = 'confirmado'
   where id = v_compra_id;

  return jsonb_build_object(
    'compra_id',       v_compra_id,
    'entradas',        v_n_entradas,
    'subtotal',        v_subtotal,
    'cargos_servicio', v_cargos,
    'total',           v_total,
    'destinatario',    v_destino_nombre  -- null si compró para sí mismo
  );
end;
$function$
;

CREATE OR REPLACE FUNCTION public.preparar_pago_entrada_qr(p_solicitud uuid, p_evento text, p_lineas jsonb, p_correo text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare uid uuid:=auth.uid(); destino uuid; ev public.eventos%rowtype; t public.tipos_ticket%rowtype;
 p public.pagos_entrada_qr%rowtype; linea record; seleccion jsonb; subtotal numeric:=0; cargos numeric; reservados integer;
 comprados integer; v_correo text:=lower(btrim(coalesce(p_correo,''))); inicio timestamptz;
begin
 if not public.qpass_cliente_activo() then raise exception 'SOLO_CLIENTE'; end if;
 perform pg_advisory_xact_lock(hashtextextended(uid::text,728));
 perform 1 from public.usuarios where id=uid and activo and rol='cliente' for share;
 if not found then raise exception 'SOLO_CLIENTE'; end if;
 if p_solicitud is null or jsonb_typeof(p_lineas) is distinct from 'array' then raise exception 'LINEAS_INVALIDAS'; end if;
 if jsonb_array_length(p_lineas) not between 1 and 10 then raise exception 'LINEAS_INVALIDAS'; end if;
 if exists(select 1 from jsonb_array_elements(p_lineas) l where jsonb_typeof(l->'tipo_ticket_id') is distinct from 'string'
   or coalesce(l->>'tipo_ticket_id','')!~'^[1-9][0-9]{0,8}$' or jsonb_typeof(l->'cantidad') is distinct from 'number'
   or coalesce(l->>'cantidad','')!~'^(10|[1-9])$') then raise exception 'LINEAS_INVALIDAS'; end if;
 if (select count(distinct l->>'tipo_ticket_id') from jsonb_array_elements(p_lineas) l)<>jsonb_array_length(p_lineas) then raise exception 'LINEAS_INVALIDAS'; end if;
 select jsonb_build_object('evento',p_evento,'correo',v_correo,'lineas',jsonb_agg(l order by (l->>'tipo_ticket_id')::integer))
 into seleccion from jsonb_array_elements(p_lineas) l;
 select * into p from public.pagos_entrada_qr where id=p_solicitud for update;
 if found then
   if p.comprador_id<>uid or p.seleccion<>seleccion then raise exception 'SOLICITUD_REUTILIZADA'; end if;
   return public.qpass_qr_dto(p.id);
 end if;
 if v_correo='' then destino:=uid;
 else
   if length(v_correo)>254 or v_correo!~'^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'CORREO_INVALIDO'; end if;
   if (select count(*) from public.usuarios where lower(btrim(usuarios.correo))=v_correo and activo and rol='cliente')<>1 then raise exception 'DESTINATARIO_NO_VALIDO'; end if;
   select id into destino from public.usuarios where lower(btrim(usuarios.correo))=v_correo and activo and rol='cliente';
   if destino=uid then raise exception 'DESTINATARIO_ES_COMPRADOR'; end if;
 end if;
 perform 1 from public.usuarios where id=destino and activo and rol='cliente' for share;
 if not found then raise exception 'DESTINATARIO_NO_VALIDO'; end if;
 select * into ev from public.eventos where id::text=p_evento and estado='publicado' and (fecha_fin is null or fecha_fin>now()) for share;
 if not found then raise exception 'EVENTO_NO_DISPONIBLE'; end if;
 inicio:=least(now()+interval '30 minutes',coalesce(ev.fecha_fin,'infinity'::timestamptz));
 if (select count(*) from public.pagos_entrada_qr where comprador_id=uid and estado='pendiente' and vence_en>now())>=3 then raise exception 'DEMASIADAS_RESERVAS'; end if;
 -- Bloqueo ordenado de tickets; el descuento llega únicamente al confirmar.
 for linea in select (l->>'tipo_ticket_id')::integer ticket,(l->>'cantidad')::integer cantidad from jsonb_array_elements(p_lineas) l order by 1 loop
   select * into t from public.tipos_ticket where id=linea.ticket and evento_id=ev.id for update;
   if not found then raise exception 'TIPO_INVALIDO'; end if;
   reservados:=public.qpass_qr_reservados(t.id);
   if t.cantidad_disponible-reservados<linea.cantidad then raise exception 'SIN_CUPO'; end if;
   select count(*) into comprados from public.entradas en join public.compras c on c.id=en.compra_id
    where c.comprador_id=uid and en.tipo_ticket_id=t.id and en.estado<>'anulada' and c.estado_pago<>'fallido';
   select comprados+coalesce(sum(l.cantidad),0)::integer into comprados from public.pagos_entrada_qr_lineas l
    join public.pagos_entrada_qr q on q.id=l.pago_id where q.comprador_id=uid and q.estado='pendiente' and q.vence_en>now() and l.ticket_id=t.id;
   if t.limite_por_usuario is not null and comprados+linea.cantidad>t.limite_por_usuario then raise exception 'LIMITE_EXCEDIDO'; end if;
   subtotal:=subtotal+t.precio*linea.cantidad;
 end loop;
 cargos:=round(subtotal*0.07,2);
 if subtotal>0 then
   inicio:=least(inicio,'2026-12-31 00:00:00-04'::timestamptz);
   if inicio<=now() then raise exception 'QR_VENCIDO'; end if;
 end if;
 insert into public.pagos_entrada_qr(id,comprador_id,destino_id,evento_id,seleccion,subtotal,cargos,total,vence_en)
 values(p_solicitud,uid,destino,ev.id,seleccion,subtotal,cargos,subtotal+cargos,inicio);
 insert into public.pagos_entrada_qr_lineas(pago_id,ticket_id,ticket_ref,nombre,precio,cantidad,limite)
 select p_solicitud,tt.id,tt.id,tt.nombre,tt.precio,(l->>'cantidad')::integer,tt.limite_por_usuario from jsonb_array_elements(p_lineas) l
 join public.tipos_ticket tt on tt.id=(l->>'tipo_ticket_id')::integer;
 return public.qpass_qr_dto(p_solicitud);
end $function$
;

CREATE OR REPLACE FUNCTION public.consultar_pago_entrada_qr(p_pago uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.qpass_cliente_activo() or not exists(select 1 from public.pagos_entrada_qr where id=p_pago and comprador_id=auth.uid()) then return null; end if;
 return public.qpass_qr_dto(p_pago);
end $function$
;

CREATE OR REPLACE FUNCTION public.cancelar_pago_entrada_qr(p_pago uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not public.qpass_cliente_activo() then raise exception 'SOLO_CLIENTE'; end if;
 update public.pagos_entrada_qr set estado='cancelado' where id=p_pago and comprador_id=auth.uid() and estado='pendiente';
 return found;
end $function$
;

CREATE OR REPLACE FUNCTION public.confirmar_pago_entrada_qr(p_pago uuid, p_comprador uuid, p_sha256 text, p_ruta text, p_referencia text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare p public.pagos_entrada_qr%rowtype; l record; t public.tipos_ticket%rowtype; compra integer; i integer;
begin
 perform pg_advisory_xact_lock(hashtextextended(p_comprador::text,728));
 perform 1 from public.usuarios where id=p_comprador and activo and rol='cliente' for share;
 if not found then raise exception 'SOLO_CLIENTE'; end if;
 select * into p from public.pagos_entrada_qr where id=p_pago and comprador_id=p_comprador for update;
 if not found then raise exception 'PAGO_NO_VALIDO'; end if;
 if p.estado='confirmado' then return public.qpass_qr_dto(p.id); end if;
 if p.estado<>'pendiente' or p.vence_en<=now() then raise exception 'RESERVA_VENCIDA'; end if;
 perform 1 from public.usuarios where id=p.destino_id and activo and rol='cliente' for share;
 if not found then raise exception 'DESTINATARIO_NO_VALIDO'; end if;
 perform 1 from public.eventos where id=p.evento_id and estado='publicado' and (fecha_fin is null or fecha_fin>now()) for share;
 if not found then raise exception 'EVENTO_NO_DISPONIBLE'; end if;
 if p.total>0 then
   if p_sha256 is null or p_sha256!~'^[0-9a-f]{64}$' or p_ruta is null
    or p_ruta!~('^'||p_comprador::text||'/'||p_pago::text||'/'||p_sha256||'\.(png|jpg|webp|pdf)$')
    or not exists(select 1 from storage.objects where bucket_id='comprobantes-pago' and name=p_ruta)
     then raise exception 'COMPROBANTE_NO_VALIDO'; end if;
   -- El adjunto no se interpreta como prueba bancaria unica.
 end if;
 update public.pagos_entrada_qr set estado='confirmando' where id=p.id;
 -- Su propia reserva deja de contarse en el trigger de cupo dentro de esta transacción.
 for l in select * from public.pagos_entrada_qr_lineas where pago_id=p.id order by ticket_ref loop
   select * into t from public.tipos_ticket where id=l.ticket_id and evento_id=p.evento_id for update;
   if not found or t.cantidad_disponible-public.qpass_qr_reservados(t.id)<l.cantidad then raise exception 'SIN_CUPO'; end if;
 end loop;
 insert into public.compras(comprador_id,subtotal,cargos_servicio,total,estado_pago,metodo_pago)
 values(p_comprador,p.subtotal,p.cargos,p.total,'confirmado',case when p.total=0 then 'gratuito' else 'qr_comprobante' end) returning id into compra;
 for l in select * from public.pagos_entrada_qr_lineas where pago_id=p.id order by ticket_ref loop
   update public.tipos_ticket set cantidad_disponible=cantidad_disponible-l.cantidad where id=l.ticket_id;
   for i in 1..l.cantidad loop
     insert into public.entradas(compra_id,tipo_ticket_id,usuario_destino_id,codigo_qr,estado)
     values(compra,l.ticket_id,p.destino_id,'QP-'||upper(replace(gen_random_uuid()::text,'-','')),'activa');
   end loop;
 end loop;
 update public.pagos_entrada_qr set estado='confirmado',compra_id=compra,
   comprobante_sha256=case when total>0 then p_sha256 end,comprobante_ruta=case when total>0 then p_ruta end,
   referencia=case when total>0 then nullif(p_referencia,'') end where id=p.id;
 return public.qpass_qr_dto(p.id);
exception when unique_violation then raise exception 'COMPROBANTE_REUTILIZADO';
end $function$
;

CREATE OR REPLACE FUNCTION public.es_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.usuarios
    where id = (select auth.uid()) and rol = 'admin'
  );
$function$
;

CREATE OR REPLACE FUNCTION public.evento_tiene_entradas(p_evento_id integer)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select case
    when exists (
      select 1 from public.eventos e
      where e.id = p_evento_id
        and (e.organizador_id = (select auth.uid()) or public.es_admin())
    )
    then exists (
      select 1
      from public.entradas en
      join public.tipos_ticket t on t.id = en.tipo_ticket_id
      where t.evento_id = p_evento_id
    )
    else false
  end;
$function$
;

CREATE OR REPLACE FUNCTION public.proteger_campos_evento()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
begin
  if (select auth.uid()) is null or public.es_admin() then
    return new;
  end if;

  if new.estado is distinct from old.estado then
    raise exception 'Solo un administrador puede cambiar el estado de un evento.' using errcode = '42501';
  end if;
  if new.organizador_id is distinct from old.organizador_id then
    raise exception 'No se puede cambiar el organizador de un evento.' using errcode = '42501';
  end if;
  if new.destacado_carrusel is distinct from old.destacado_carrusel then
    raise exception 'Solo un administrador puede destacar un evento en la landing.' using errcode = '42501';
  end if;
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.eliminar_evento_sin_ventas(p_evento_id integer)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
declare
  v_borrados integer;
begin
  if public.evento_tiene_entradas(p_evento_id) then
    raise exception 'CON_VENTAS';
  end if;

  delete from public.tipos_ticket where evento_id = p_evento_id;
  delete from public.eventos where id = p_evento_id;
  get diagnostics v_borrados = row_count;

  if v_borrados = 0 then
    raise exception 'NO_ENCONTRADO'; -- no existe o no es tuyo (y revierte el borrado de tickets)
  end if;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.estadisticas_evento(p_evento_id integer)
 RETURNS TABLE(usuarios bigint, entradas_vendidas bigint, ingreso_entradas numeric, ingreso_servicios numeric, ingreso_total numeric)
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_entradas  bigint;
  v_usuarios  bigint;
  v_subtotal  numeric;
  v_servicios numeric;
begin
  if not exists (
    select 1 from public.eventos e
    where e.id = p_evento_id
      and (e.organizador_id = (select auth.uid()) or public.es_admin())
  ) then
    raise exception 'Sin permisos para ver las estadísticas de este evento.' using errcode = '42501';
  end if;

  select count(en.id), count(distinct en.usuario_destino_id), coalesce(sum(t.precio), 0)
    into v_entradas, v_usuarios, v_subtotal
  from public.entradas en
  join public.tipos_ticket t on t.id = en.tipo_ticket_id
  join public.compras c on c.id = en.compra_id
  where t.evento_id = p_evento_id
    and c.estado_pago = 'confirmado'
    and en.estado <> 'anulada';

  -- cada compra es de UN solo evento, así que sus cargos de servicio le pertenecen
  select coalesce(sum(c.cargos_servicio), 0)
    into v_servicios
  from public.compras c
  where c.estado_pago = 'confirmado'
    and exists (
      select 1
      from public.entradas en
      join public.tipos_ticket t on t.id = en.tipo_ticket_id
      where en.compra_id = c.id and t.evento_id = p_evento_id
    );

  return query select v_usuarios, v_entradas, v_subtotal, v_servicios, v_subtotal + v_servicios;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.consultar_propietario_qr_organizador(p_evento integer, p_codigo text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_resultado jsonb; v_codigo text:=btrim(p_codigo);
begin
  if not exists(select 1 from public.usuarios where id=auth.uid() and rol='organizador' and activo)
    or not exists(select 1 from public.eventos where id=p_evento and organizador_id=auth.uid()) then
    raise exception 'SIN_PERMISOS' using errcode='42501';
  end if;
  if v_codigo is null or length(v_codigo) not between 1 and 255 then
    raise exception 'DATOS_INVALIDOS' using errcode='22023';
  end if;
  -- Se devuelve al destinatario de la entrada, no al comprador de un regalo.
  select jsonb_build_object('nombreCompleto',u.nombre,'correo',u.correo,'evento',ev.titulo,
    'origen','digital','estadoEntrada',en.estado)
  into v_resultado from public.entradas en
  join public.tipos_ticket t on t.id=en.tipo_ticket_id
  join public.eventos ev on ev.id=t.evento_id
  join public.usuarios u on u.id=en.usuario_destino_id
  where en.codigo_qr=v_codigo and ev.id=p_evento and ev.organizador_id=auth.uid();
  if v_resultado is not null then return v_resultado; end if;
  select jsonb_build_object('nombreCompleto',u.nombre,'correo',u.correo,'evento',ev.titulo,
    'origen','fisico','estadoEntrada',en.estado)
  into v_resultado from public.vinculos_qr_fisico v
  join public.lotes_qr_fisico l on l.id=v.lote_id
  join public.entradas en on en.id=v.entrada_id and en.usuario_destino_id=v.usuario_id
  join public.tipos_ticket t on t.id=en.tipo_ticket_id and t.evento_id=l.evento_id
  join public.eventos ev on ev.id=t.evento_id
  join public.usuarios u on u.id=en.usuario_destino_id
  where v.codigo_qr=v_codigo and ev.id=p_evento and ev.organizador_id=auth.uid();
  return v_resultado;
end $function$
;

CREATE OR REPLACE FUNCTION public.usuarios_proteger_campos()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
begin
  if current_user not in ('authenticated', 'anon') or public.es_admin() then
    return new;
  end if;
  if new.id is distinct from old.id
     or new.rol is distinct from old.rol
     or new.activo is distinct from old.activo
     or new.correo is distinct from old.correo then
    raise exception 'Solo un administrador puede cambiar el rol, el estado o el correo.'
      using errcode = '42501';
  end if;
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.sincronizar_correo_usuario()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.email is distinct from old.email then
    update public.usuarios set correo = new.email where id = new.id;
  end if;
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.listar_reportes_admin(p_tipo text DEFAULT ''::text, p_estado text DEFAULT ''::text, p_busqueda text DEFAULT ''::text)
 RETURNS TABLE(id integer, tipo text, descripcion text, estado text, creado_en timestamp with time zone, usuario text, correo text, evento text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if auth.uid() is null or not public.es_admin() then
    raise exception 'No tienes permisos de administrador.' using errcode = '42501';
  end if;
  if p_tipo not in ('', 'entrada', 'recarga', 'acceso')
     or p_estado not in ('', 'pendiente', 'solucionado') then
    raise exception 'Filtros inválidos.' using errcode = '22023';
  end if;
  return query
  select r.id, r.tipo, r.descripcion, r.estado, r.creado_en, u.nombre::text, u.correo::text, e.titulo::text
  from (
    select re.id, 'entrada'::text as tipo, re.descripcion, re.estado::text, re.creado_en, re.usuario_id, tt.evento_id
    from public.reportes_entrada re
    join public.entradas en on en.id = re.entrada_id
    join public.tipos_ticket tt on tt.id = en.tipo_ticket_id
    union all
    select rr.id, 'recarga'::text, rr.descripcion, rr.estado::text, rr.creado_en, rr.usuario_id, rc.evento_id
    from public.reportes_recarga rr join public.recargas rc on rc.id = rr.recarga_id
    union all
    select ra.id, 'acceso'::text, ra.descripcion, ra.estado::text, ra.creado_en, ra.usuario_id, tt.evento_id
    from public.reportes_acceso ra
    join public.registros_acceso ac on ac.id = ra.registro_acceso_id
    join public.entradas en on en.id = ac.entrada_id
    join public.tipos_ticket tt on tt.id = en.tipo_ticket_id
  ) r
  join public.usuarios u on u.id = r.usuario_id
  join public.eventos e on e.id = r.evento_id
  where (p_tipo = '' or r.tipo = p_tipo)
    and (p_estado = '' or r.estado = p_estado)
    and (coalesce(p_busqueda, '') = '' or position(lower(left(p_busqueda, 80)) in lower(
      r.descripcion || ' ' || u.nombre || ' ' || u.correo || ' ' || e.titulo)) > 0)
  order by r.creado_en desc, r.tipo, r.id desc
  limit 100;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.resolver_reporte_admin(p_tipo text, p_id integer)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_count integer;
begin
  if auth.uid() is null or not public.es_admin() then
    raise exception 'No tienes permisos de administrador.' using errcode = '42501';
  end if;
  if p_tipo = 'entrada' then
    update public.reportes_entrada set estado = 'solucionado' where id = p_id;
  elsif p_tipo = 'recarga' then
    update public.reportes_recarga set estado = 'solucionado' where id = p_id;
  elsif p_tipo = 'acceso' then
    update public.reportes_acceso set estado = 'solucionado' where id = p_id;
  else
    raise exception 'Tipo de reporte inválido.' using errcode = '22023';
  end if;
  get diagnostics v_count = row_count;
  return v_count = 1;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.qpass_autorizado_evento(p_evento integer, p_roles text[])
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (
    select 1 from public.usuarios u where u.id = auth.uid() and u.activo
    and (u.rol::text = 'admin' or (u.rol::text = any(p_roles) and exists (
      select 1 from public.asignaciones_staff a where a.usuario_id = u.id
      and a.evento_id = p_evento and a.rol_staff = u.rol
    )))
  );
$function$
;

CREATE OR REPLACE FUNCTION public.generar_lote_qr(p_evento integer, p_cantidad integer, p_solicitud uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_lote public.lotes_qr_fisico%rowtype;
begin
  if not public.qpass_autorizado_evento(p_evento, array[]::text[]) then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if p_cantidad is null or p_cantidad not between 1 and 200 or p_solicitud is null then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  if not exists(select 1 from public.eventos where id=p_evento and tipo_acceso='qr_fisico') then
    raise exception 'EVENTO_NO_FISICO';
  end if;
  insert into public.lotes_qr_fisico(evento_id,cantidad,generado_por,solicitud_id)
  values(p_evento,p_cantidad,auth.uid(),p_solicitud) on conflict(solicitud_id) do nothing returning * into v_lote;
  if v_lote.id is null then
    select * into v_lote from public.lotes_qr_fisico where solicitud_id=p_solicitud;
    if v_lote.evento_id<>p_evento or v_lote.cantidad<>p_cantidad or v_lote.generado_por<>auth.uid() then
      raise exception 'SOLICITUD_REUTILIZADA';
    end if;
    return v_lote.id;
  end if;
  insert into public.vinculos_qr_fisico(lote_id,codigo_qr)
  select v_lote.id,'QPF-' || upper(replace(gen_random_uuid()::text,'-','')) from generate_series(1,p_cantidad);
  return v_lote.id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.consultar_lote_qr(p_lote integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_lote public.lotes_qr_fisico%rowtype; v_result jsonb;
begin
  if not public.qpass_autorizado_evento(null,array[]::text[]) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  select * into v_lote from public.lotes_qr_fisico where id=p_lote;
  if not found then raise exception 'LOTE_NO_ENCONTRADO'; end if;
  select jsonb_build_object('id',v_lote.id,'eventoId',v_lote.evento_id,'cantidad',v_lote.cantidad,
    'evento',e.titulo,'codigos',(select coalesce(jsonb_agg(jsonb_build_object(
      'codigo',v.codigo_qr,'vinculado',v.entrada_id is not null) order by v.id),'[]'::jsonb)
      from public.vinculos_qr_fisico v where v.lote_id=p_lote)) into v_result
    from public.eventos e where e.id=v_lote.evento_id;
  return v_result;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.consultar_saldo_venta(p_evento integer, p_negocio integer, p_codigo text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_identidad jsonb; v_resultado jsonb;
begin
  if not public.devd_negocio_autorizado(p_evento,p_negocio) then
    raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  v_identidad:=public.identificar_qr(p_codigo,p_evento);
  if (v_identidad->>'identificacionValida')::boolean is distinct from true then
    raise exception 'QR_NO_VALIDO_PARA_VENTA'; end if;
  select jsonb_build_object('entradaId',v_identidad->'entradaId','nombre',v_identidad->>'nombre',
    'saldo',s.saldo::text,'reservado',s.reservado::text,'gastable',(s.saldo-s.reservado)::text)
    into v_resultado from public.saldos_puntos s
    where s.usuario_id=(v_identidad->>'usuarioId')::uuid and s.evento_id=p_evento;
  if v_resultado is null then raise exception 'SALDO_NO_DISPONIBLE'; end if;
  return v_resultado;
end $function$
;

CREATE OR REPLACE FUNCTION public.cobrar_venta(p_evento integer, p_negocio integer, p_codigo text, p_lineas jsonb, p_solicitud uuid, p_total_esperado numeric)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_uid uuid:=auth.uid(); v_ayudante integer; v_identidad jsonb; v_revalidada jsonb;
  v_payload jsonb; v_lineas jsonb; v_previa public.ventas%rowtype;
  v_saldo public.saldos_puntos%rowtype; v_total numeric:=0; v_id integer;
  v_linea record; v_producto public.productos%rowtype; v_negocio public.negocios%rowtype;
  v_precio numeric; v_cantidad integer; v_productos jsonb:='[]'; v_respuesta jsonb;
begin
  if current_setting('transaction_isolation')<>'read committed' then raise exception 'AISLAMIENTO_NO_SOPORTADO'; end if;
  if v_uid is null then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if p_evento is null or p_negocio is null or p_solicitud is null
    or p_codigo is null or length(p_codigo) not between 1 and 255
    or p_total_esperado is null or p_total_esperado<0 or p_total_esperado>99999999.99
    or p_total_esperado='NaN'::numeric or p_total_esperado<>round(p_total_esperado,2)
    or jsonb_typeof(p_lineas) is distinct from 'array' then raise exception 'DATOS_INVALIDOS'; end if;
  if jsonb_array_length(p_lineas) not between 1 and 50 then raise exception 'LINEAS_INVALIDAS'; end if;
  for v_linea in select value as dato from jsonb_array_elements(p_lineas) loop
    if jsonb_typeof(v_linea.dato) is distinct from 'object' then raise exception 'LINEAS_INVALIDAS'; end if;
    if (select count(*) from jsonb_object_keys(v_linea.dato))<>2
      or coalesce(v_linea.dato->>'producto_id','') !~ '^[1-9][0-9]{0,8}$'
      or jsonb_typeof(v_linea.dato->'cantidad') is distinct from 'number'
      or coalesce(v_linea.dato->>'cantidad','') !~ '^[1-9][0-9]{0,2}$' then raise exception 'LINEAS_INVALIDAS'; end if;
  end loop;
  if (select count(distinct (x->>'producto_id')::integer) from jsonb_array_elements(p_lineas) x)
    <>jsonb_array_length(p_lineas) then raise exception 'PRODUCTO_REPETIDO'; end if;
  select jsonb_agg(jsonb_build_object('producto_id',(x->>'producto_id')::integer,
    'cantidad',(x->>'cantidad')::integer) order by (x->>'producto_id')::integer)
    into v_lineas from jsonb_array_elements(p_lineas) x;
  v_payload:=jsonb_build_object('evento',p_evento,'negocio',p_negocio,'lineas',v_lineas,
    'qr_sha256',encode(sha256(convert_to(p_codigo,'UTF8')),'hex'),'total_esperado',p_total_esperado);
  perform pg_advisory_xact_lock(hashtextextended('devd:venta:'||v_uid::text||':'||p_solicitud::text,0));

  -- Bloquear autorizaciones frente a bajas concurrentes. Se permite más de un negocio.
  perform u.id from public.usuarios u where u.id=v_uid and u.activo and u.rol='ayudante' for share;
  if not found then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  perform s.id from public.asignaciones_staff s where s.usuario_id=v_uid and s.evento_id=p_evento
    and s.rol_staff='ayudante' for share;
  if not found then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  select * into v_negocio from public.negocios where id=p_negocio and estado for share;
  if not found then raise exception 'NEGOCIO_NO_AUTORIZADO' using errcode='42501'; end if;
  perform negocio_id from public.negocios_eventos where negocio_id=p_negocio and evento_id=p_evento and activo for share;
  if not found then raise exception 'NEGOCIO_NO_AUTORIZADO' using errcode='42501'; end if;
  select id into v_ayudante from public.ayudantes where usuario_id=v_uid and negocio_id=p_negocio and activo for share;
  if not found then raise exception 'NEGOCIO_NO_AUTORIZADO' using errcode='42501'; end if;

  -- Respuesta perdida: recuperar ANTES de volver a validar QR/precios/saldo.
  select * into v_previa from public.ventas where cobrador_id=v_uid and solicitud_id=p_solicitud;
  if found then
    if v_previa.solicitud_payload is distinct from v_payload then raise exception 'SOLICITUD_REUTILIZADA'; end if;
    if v_previa.confirmada_en is null or v_previa.respuesta is null then raise exception 'VENTA_INCONSISTENTE'; end if;
    return v_previa.respuesta;
  end if;

  perform id from public.eventos where id=p_evento and estado='publicado'
    and (fecha_fin is null or fecha_fin>=now()) for share;
  if not found then raise exception 'EVENTO_NO_DISPONIBLE'; end if;
  v_identidad:=public.identificar_qr(p_codigo,p_evento);
  -- Orden relativo compartido con A: compra -> ticket -> entrada -> manilla.
  -- SHARE permite ventas paralelas; el saldo serializa los débitos distintos.
  perform c.id from public.compras c join public.entradas en on en.compra_id=c.id
    where en.id=(v_identidad->>'entradaId')::integer for share of c;
  perform t.id from public.tipos_ticket t join public.entradas en on en.tipo_ticket_id=t.id
    where en.id=(v_identidad->>'entradaId')::integer for share of t;
  perform id from public.entradas where id=(v_identidad->>'entradaId')::integer for share;
  perform id from public.vinculos_qr_fisico where codigo_qr=p_codigo for share;
  perform id from public.usuarios where id=(v_identidad->>'usuarioId')::uuid and activo for share;
  if not found then raise exception 'QR_NO_VALIDO_PARA_VENTA'; end if;
  v_revalidada:=public.identificar_qr(p_codigo,p_evento);
  if v_revalidada->'entradaId' is distinct from v_identidad->'entradaId'
    or v_revalidada->'usuarioId' is distinct from v_identidad->'usuarioId'
    or (v_revalidada->>'identificacionValida')::boolean is distinct from true then
    raise exception 'QR_NO_VALIDO_PARA_VENTA'; end if;

  -- Productos bloqueados por id en orden común; jamás usar precios del cliente.
  for v_producto in select p.* from public.productos p where p.id in
    (select (x->>'producto_id')::integer from jsonb_array_elements(v_lineas) x)
    order by p.id for share
  loop
    if v_producto.negocio_id<>p_negocio or not v_producto.disponible or v_producto.precio='NaN'::numeric then
      raise exception 'PRODUCTO_NO_DISPONIBLE'; end if;
    select (x->>'cantidad')::integer into v_cantidad from jsonb_array_elements(v_lineas) x
      where (x->>'producto_id')::integer=v_producto.id;
    v_precio:=v_producto.precio;
    v_total:=v_total+v_precio*v_cantidad;
    v_productos:=v_productos||jsonb_build_array(jsonb_build_object('id',v_producto.id,
      'nombre',v_producto.nombre,'cantidad',v_cantidad,'precio',v_precio));
  end loop;
  if jsonb_array_length(v_productos)<>jsonb_array_length(v_lineas) then raise exception 'PRODUCTO_NO_DISPONIBLE'; end if;
  if v_total>99999999.99 then raise exception 'TOTAL_FUERA_DE_RANGO'; end if;
  if v_total<>p_total_esperado then raise exception 'PRECIO_CAMBIO'; end if;
  select * into v_saldo from public.saldos_puntos where usuario_id=(v_revalidada->>'usuarioId')::uuid
    and evento_id=p_evento for update;
  if not found then raise exception 'SALDO_NO_DISPONIBLE'; end if;
  if v_saldo.saldo-v_saldo.reservado<v_total then raise exception 'SALDO_INSUFICIENTE'; end if;

  insert into public.ventas(ayudante_id,cobrador_id,cliente_id,evento_id,negocio_id,total,
    solicitud_id,solicitud_payload,negocio_nombre_historico,entrada_id)
  values(v_ayudante,v_uid,(v_revalidada->>'usuarioId')::uuid,p_evento,p_negocio,v_total,
    p_solicitud,v_payload,v_negocio.nombre,(v_revalidada->>'entradaId')::integer) returning id into v_id;
  insert into public.venta_items(venta_id,producto_id,cantidad,precio_unitario,producto_nombre_historico)
    select v_id,(x->>'id')::integer,(x->>'cantidad')::integer,(x->>'precio')::numeric,x->>'nombre'
    from jsonb_array_elements(v_productos) x;
  update public.saldos_puntos set saldo=saldo-v_total where id=v_saldo.id;
  v_respuesta:=public.devd_venta_dto(v_id);
  update public.ventas set confirmada_en=now(),respuesta=v_respuesta where id=v_id;
  return v_respuesta;
end $function$
;

CREATE OR REPLACE FUNCTION public.consultar_resumen_ventas(p_evento integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_resultado jsonb; v_hoy date:=(now() at time zone 'America/La_Paz')::date;
begin
  if not exists(select 1 from public.usuarios where id=auth.uid() and activo and rol='ayudante')
    or not public.qpass_autorizado_evento(p_evento,array['ayudante']) then
    raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  select jsonb_build_object('ventasDia',count(*) filter(where (v.creado_en at time zone 'America/La_Paz')::date=v_hoy),
    'ventasMes',count(*) filter(where date_trunc('month',v.creado_en at time zone 'America/La_Paz')=date_trunc('month',v_hoy::timestamp)),
    'puntosCobrados',coalesce(sum(v.total),0)::text,'cantidadConfirmadas',count(*)) into v_resultado
    from public.ventas v where v.evento_id=p_evento and v.cobrador_id=auth.uid()
      and public.devd_venta_visible(v.id,p_evento);
  return v_resultado;
end $function$
;

CREATE OR REPLACE FUNCTION public.consultar_historial_ventas(p_evento integer, p_desde date DEFAULT NULL::date, p_hasta date DEFAULT NULL::date, p_negocio integer DEFAULT NULL::integer, p_referencia text DEFAULT ''::text, p_antes integer DEFAULT NULL::integer, p_limite integer DEFAULT 25)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_ids integer[]; v_resultado jsonb; v_catalogo jsonb;
begin
  v_catalogo:=public.consultar_catalogo_ayudante(p_evento);
  if p_limite is null or p_limite not between 1 and 100 or p_referencia is null
    or length(p_referencia)>80 or (p_desde is not null and p_hasta is not null and p_desde>p_hasta)
    or (p_antes is not null and p_antes<1) then raise exception 'DATOS_INVALIDOS'; end if;
  -- Cursor de id descendente, estable e independiente de fechas iguales.
  select array_agg(x.id order by x.id desc) into v_ids from (
    select v.id from public.ventas v where v.evento_id=p_evento and v.cobrador_id=auth.uid()
      and public.devd_venta_visible(v.id,p_evento)
      and (p_negocio is null or v.negocio_id=p_negocio)
      and (p_desde is null or v.creado_en>=p_desde::timestamp at time zone 'America/La_Paz')
      and (p_hasta is null or v.creado_en<(p_hasta+1)::timestamp at time zone 'America/La_Paz')
      and (p_referencia='' or position(lower(p_referencia) in lower('QV-'||v.id))>0)
      and (p_antes is null or v.id<p_antes) order by v.id desc limit p_limite+1
  ) x;
  select jsonb_build_object('ventas',coalesce((select jsonb_agg(public.devd_venta_dto(id) order by id desc)
    from unnest(v_ids[1:p_limite]) id),'[]'::jsonb),'negocios',v_catalogo->'negocios',
    'siguienteCursor',case when cardinality(v_ids)>p_limite then v_ids[p_limite]::text else null end)
    into v_resultado;
  return v_resultado;
end $function$
;

CREATE OR REPLACE FUNCTION public.vincular_manilla(p_codigo text, p_entrada_codigo text, p_carnet text)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_entrada public.entradas%rowtype; v_manilla public.vinculos_qr_fisico%rowtype; v_evento integer; v_lote_evento integer;
begin
  if not public.qpass_autorizado_evento(null,array[]::text[]) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  -- Orden común: compra -> ticket -> entrada -> manilla.
  perform c.id from public.compras c join public.entradas en on en.compra_id=c.id
    where en.codigo_qr=p_entrada_codigo for update of c;
  perform t.id from public.tipos_ticket t join public.entradas en on en.tipo_ticket_id=t.id
    where en.codigo_qr=p_entrada_codigo for update of t;
  select * into v_entrada from public.entradas where codigo_qr=p_entrada_codigo for update;
  if not found then raise exception 'ENTRADA_NO_ENCONTRADA'; end if;
  if v_entrada.estado<>'activa' or not exists(select 1 from public.compras where id=v_entrada.compra_id and estado_pago='confirmado') then
    raise exception 'ENTRADA_NO_VALIDA';
  end if;
  select t.evento_id into v_evento from public.tipos_ticket t join public.eventos e on e.id=t.evento_id
    where t.id=v_entrada.tipo_ticket_id and e.tipo_acceso='qr_fisico';
  if v_evento is null then raise exception 'EVENTO_NO_FISICO'; end if;
  if p_carnet is null or btrim(p_carnet)='' or not exists(select 1 from public.usuarios
    where id=v_entrada.usuario_destino_id and activo and carnet_identidad=btrim(p_carnet)) then
    raise exception 'IDENTIDAD_NO_COINCIDE';
  end if;
  select * into v_manilla from public.vinculos_qr_fisico where codigo_qr=p_codigo for update;
  if not found then raise exception 'MANILLA_NO_ENCONTRADA'; end if;
  select evento_id into v_lote_evento from public.lotes_qr_fisico where id=v_manilla.lote_id;
  if v_lote_evento<>v_evento then raise exception 'EVENTO_NO_COINCIDE'; end if;
  if v_manilla.entrada_id=v_entrada.id and v_manilla.usuario_id=v_entrada.usuario_destino_id then return v_entrada.id; end if;
  if v_manilla.entrada_id is not null or v_manilla.usuario_id is not null then raise exception 'MANILLA_YA_VINCULADA'; end if;
  if exists(select 1 from public.vinculos_qr_fisico where entrada_id=v_entrada.id) then raise exception 'ENTRADA_YA_VINCULADA'; end if;
  update public.vinculos_qr_fisico set entrada_id=v_entrada.id,usuario_id=v_entrada.usuario_destino_id,
    carnet_identidad=btrim(p_carnet),vinculado_en=now() where id=v_manilla.id;
  return v_entrada.id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.identificar_qr(p_codigo text, p_evento integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_id integer; v_origen text:='digital'; v_result jsonb;
begin
  if not public.qpass_autorizado_evento(p_evento,array['supervisor','recargador','ayudante','devolucion']) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if p_codigo is null or length(p_codigo) not between 1 and 255 or p_evento is null then raise exception 'DATOS_INVALIDOS' using errcode='22023'; end if;
  select id into v_id from public.entradas where codigo_qr=p_codigo;
  if v_id is null then
    v_origen:='fisico';
    select v.entrada_id into v_id from public.vinculos_qr_fisico v join public.lotes_qr_fisico l on l.id=v.lote_id where v.codigo_qr=p_codigo and l.evento_id=p_evento;
  end if;
  select jsonb_build_object('entradaId',en.id,'usuarioId',u.id,'nombre',u.nombre,'eventoId',t.evento_id,
    'origen',v_origen,'estadoEntrada',en.estado,'pagoConfirmado',c.estado_pago='confirmado',
    'aptaIngreso',en.estado='activa' and c.estado_pago='confirmado' and u.activo,
    'identificacionValida',en.estado in ('activa','usada') and c.estado_pago='confirmado' and u.activo)
  into v_result from public.entradas en join public.tipos_ticket t on t.id=en.tipo_ticket_id
  join public.compras c on c.id=en.compra_id join public.usuarios u on u.id=en.usuario_destino_id
  where en.id=v_id and t.evento_id=p_evento;
  if v_result is null then raise exception 'QR_NO_VALIDO_PARA_EVENTO'; end if;
  return v_result;
end $function$
;

CREATE OR REPLACE FUNCTION public.devc_dueno_activo()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (
    select 1 from public.usuarios
    where id = auth.uid() and activo and rol = 'negocio'
  );
$function$
;

CREATE OR REPLACE FUNCTION public.devc_es_dueno(p_negocio integer)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (
    select 1 from public.negocios
    where id = p_negocio and dueno_id = auth.uid()
  ) and public.devc_dueno_activo();
$function$
;

CREATE OR REPLACE FUNCTION public.resumen_dashboard(p_evento integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_rol text; v_result jsonb;
begin
  select rol::text into v_rol from public.usuarios where id=auth.uid() and activo;
  if v_rol is null then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if p_evento is null then
    if v_rol<>'admin' then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
    select jsonb_build_object(
      'entradas',(select count(*) from public.entradas en join public.compras c on c.id=en.compra_id where c.estado_pago='confirmado' and en.estado<>'anulada'),
      'compras',(select count(*) from public.compras where estado_pago='confirmado'),
      'ingresos',(select coalesce(sum(total),0) from public.compras where estado_pago='confirmado'),
      'usuarios',(select count(*) from public.usuarios),
      'eventos',(select count(*) from public.eventos where estado='publicado' and (fecha_fin is null or fecha_fin>now())),
      'historial',(select coalesce(jsonb_agg(x order by x.creado_en desc),'[]'::jsonb) from
        (select id,total,creado_en from public.compras where estado_pago='confirmado' order by creado_en desc,id desc limit 10) x)
    ) into v_result;
  else
    if v_rol<>'organizador' or not exists(select 1 from public.eventos where id=p_evento and organizador_id=auth.uid()) then
      raise exception 'SIN_PERMISOS' using errcode='42501';
    end if;
    with entradas_evento as (
      select en.* from public.entradas en join public.tipos_ticket t on t.id=en.tipo_ticket_id
      join public.compras c on c.id=en.compra_id where t.evento_id=p_evento and c.estado_pago='confirmado' and en.estado<>'anulada'
    ), compras_evento as (
      select c.id,c.total,c.creado_en from public.compras c
      where c.id in (select compra_id from entradas_evento)
    )
    select jsonb_build_object('entradas',(select count(*) from entradas_evento),
      'compras',(select count(*) from compras_evento),
      'ingresos',(select coalesce(sum(total),0) from compras_evento),
      'usuarios',(select count(distinct usuario_destino_id) from entradas_evento),
      'eventos',1,
      'historial',(select coalesce(jsonb_agg(x order by x.creado_en desc),'[]'::jsonb) from
        (select * from compras_evento order by creado_en desc,id desc limit 10) x)) into v_result;
  end if;
  return v_result;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.comprar_entradas_prueba(p_evento_id text, p_lineas jsonb, p_correo_destino text, p_solicitud_id uuid, p_resultado text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_uid uuid := auth.uid(); v_seleccion jsonb; v_anterior public.intentos_compra_prueba%rowtype; v_respuesta jsonb;
begin
  if v_uid is null then raise exception 'NO_AUTH'; end if;
  if p_solicitud_id is null or p_resultado is null or p_resultado not in ('aprobado','rechazado','vencido') then raise exception 'PRUEBA_INVALIDA'; end if;
  if p_lineas is null or jsonb_typeof(p_lineas)<>'array' then raise exception 'LINEAS_INVALIDAS'; end if;
  v_seleccion := jsonb_build_object('evento',p_evento_id,'lineas',p_lineas,
    'destino',lower(btrim(coalesce(p_correo_destino,''))),'resultado',p_resultado);
  -- Serializa reintentos de una misma solicitud, sin mezclar usuarios.
  perform pg_advisory_xact_lock(hashtextextended(v_uid::text || ':' || p_solicitud_id::text,0));
  select * into v_anterior from public.intentos_compra_prueba where usuario_id=v_uid and solicitud_id=p_solicitud_id;
  if found then
    if v_anterior.seleccion<>v_seleccion then raise exception 'SOLICITUD_REUTILIZADA'; end if;
    return v_anterior.respuesta;
  end if;
  if p_resultado='aprobado' then
    v_respuesta := public.comprar_entradas(p_evento_id,p_lineas,p_correo_destino) || jsonb_build_object('modo','prueba');
  else
    v_respuesta := jsonb_build_object('modo','prueba','error',case when p_resultado='rechazado' then 'PAGO_PRUEBA_RECHAZADO' else 'PAGO_PRUEBA_VENCIDO' end);
  end if;
  insert into public.intentos_compra_prueba(usuario_id,solicitud_id,seleccion,respuesta)
    values(v_uid,p_solicitud_id,v_seleccion,v_respuesta);
  return v_respuesta;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.eventos_supervisor()
 RETURNS TABLE(id integer, titulo text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select e.id,e.titulo::text from public.eventos e where e.estado='publicado'
    and public.qpass_autorizado_evento(e.id,array['supervisor']) order by e.fecha_evento desc;
$function$
;

CREATE OR REPLACE FUNCTION public.registrar_acceso(p_codigo text, p_evento integer, p_permitir boolean, p_foto text, p_solicitud uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_identidad jsonb; v_entrada public.entradas%rowtype; v_previo public.registros_acceso%rowtype; v_id integer;
begin
  if not public.qpass_autorizado_evento(p_evento,array['supervisor']) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if p_solicitud is null or p_permitir is null then raise exception 'DATOS_INVALIDOS'; end if;
  perform pg_advisory_xact_lock(hashtextextended(auth.uid()::text||':acceso:'||p_solicitud::text,0));
  select * into v_previo from public.registros_acceso where supervisor_id=auth.uid() and solicitud_id=p_solicitud;
  if found then
    if v_previo.codigo_leido is distinct from p_codigo or (v_previo.resultado='permitido')<>p_permitir or v_previo.foto_url is distinct from p_foto
      or not exists(select 1 from public.entradas en join public.tipos_ticket t on t.id=en.tipo_ticket_id where en.id=v_previo.entrada_id and t.evento_id=p_evento)
    then raise exception 'SOLICITUD_REUTILIZADA'; end if;
    return jsonb_build_object('id',v_previo.id,'resultado',v_previo.resultado,'repetido',true);
  end if;
  v_identidad:=public.identificar_qr(p_codigo,p_evento);
  if p_foto is null or split_part(p_foto,'/',1)<>auth.uid()::text or split_part(p_foto,'/',2)<>p_evento::text
    or not exists(select 1 from storage.objects where bucket_id='accesos' and name=p_foto) then raise exception 'FOTO_REQUERIDA'; end if;
  perform c.id from public.compras c join public.entradas en on en.compra_id=c.id where en.id=(v_identidad->>'entradaId')::integer for update of c;
  perform t.id from public.tipos_ticket t join public.entradas en on en.tipo_ticket_id=t.id where en.id=(v_identidad->>'entradaId')::integer for update of t;
  select * into v_entrada from public.entradas where id=(v_identidad->>'entradaId')::integer for update;
  -- Revalidar después de los bloqueos: una consulta anterior no autoriza el ingreso.
  v_identidad:=public.identificar_qr(p_codigo,p_evento);
  if p_permitir then
    if not (v_identidad->>'aptaIngreso')::boolean then raise exception 'ENTRADA_NO_APTA'; end if;
    update public.entradas set estado='usada' where id=v_entrada.id;
  end if;
  insert into public.registros_acceso(supervisor_id,entrada_id,resultado,foto_url,solicitud_id,codigo_leido)
    values(auth.uid(),v_entrada.id,case when p_permitir then 'permitido'::public.resultado_acceso else 'denegado'::public.resultado_acceso end,p_foto,p_solicitud,p_codigo) returning id into v_id;
  return jsonb_build_object('id',v_id,'resultado',case when p_permitir then 'permitido' else 'denegado' end,'repetido',false);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.historial_accesos(p_evento integer, p_resultado text DEFAULT ''::text, p_fecha date DEFAULT NULL::date, p_incluir_eliminados boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_result jsonb;
begin
  if not public.qpass_autorizado_evento(p_evento,array['supervisor']) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if p_resultado not in ('','permitido','denegado') then raise exception 'DATOS_INVALIDOS'; end if;
  select coalesce(jsonb_agg(x order by x.registrado_en desc,x.id desc),'[]'::jsonb) into v_result from (
    select a.id,a.resultado,a.registrado_en,a.foto_url,a.observacion,a.eliminado,a.version,u.nombre,
      (select coalesce(jsonb_agg(jsonb_build_object('id',r.id,'descripcion',r.descripcion,'estado',r.estado) order by r.creado_en desc),'[]'::jsonb)
       from public.reportes_acceso r where r.registro_acceso_id=a.id and r.usuario_id=auth.uid()) as reportes,
      (select coalesce(jsonb_agg(jsonb_build_object('motivo',au.motivo,'fecha',au.creado_en,'antes',au.antes->>'resultado','despues',au.despues->>'resultado') order by au.creado_en desc),'[]'::jsonb)
       from public.auditoria_accesos au where au.registro_id=a.id) as correcciones
    from public.registros_acceso a join public.entradas en on en.id=a.entrada_id join public.tipos_ticket t on t.id=en.tipo_ticket_id
    join public.usuarios u on u.id=en.usuario_destino_id where t.evento_id=p_evento
      and (a.supervisor_id=auth.uid() or public.qpass_autorizado_evento(null,array[]::text[]))
      and (p_incluir_eliminados or not a.eliminado) and (p_resultado='' or a.resultado::text=p_resultado)
      and (p_fecha is null or (a.registrado_en at time zone 'America/La_Paz')::date=p_fecha)
    order by a.registrado_en desc,a.id desc limit 100
  ) x;
  return v_result;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.corregir_acceso(p_id integer, p_version integer, p_resultado text, p_observacion text, p_motivo text, p_eliminar boolean DEFAULT false)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_reg public.registros_acceso%rowtype; v_after public.registros_acceso%rowtype; v_evento integer; v_entrada public.entradas%rowtype;
begin
  select a.* into v_reg from public.registros_acceso a where id=p_id;
  select t.evento_id into v_evento from public.entradas en join public.tipos_ticket t on t.id=en.tipo_ticket_id where en.id=v_reg.entrada_id;
  if not found or not public.qpass_autorizado_evento(v_evento,array['supervisor']) or
    (v_reg.supervisor_id<>auth.uid() and not public.qpass_autorizado_evento(null,array[]::text[])) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if p_resultado is null or p_resultado not in ('permitido','denegado') or p_eliminar is null or length(btrim(coalesce(p_motivo,''))) not between 5 and 500 or length(coalesce(p_observacion,''))>1000 then raise exception 'DATOS_INVALIDOS'; end if;
  perform c.id from public.compras c join public.entradas en on en.compra_id=c.id where en.id=v_reg.entrada_id for update of c;
  perform t.id from public.tipos_ticket t join public.entradas en on en.tipo_ticket_id=t.id where en.id=v_reg.entrada_id for update of t;
  select * into v_entrada from public.entradas where id=v_reg.entrada_id for update;
  select * into v_reg from public.registros_acceso where id=p_id for update;
  if v_reg.version is distinct from p_version or v_reg.eliminado then raise exception 'REGISTRO_CAMBIO'; end if;
  if not p_eliminar and p_resultado='permitido' and v_reg.resultado='denegado' then
    if v_entrada.estado<>'activa' or not exists(select 1 from public.compras where id=v_entrada.compra_id and estado_pago='confirmado')
       or not exists(select 1 from public.usuarios where id=v_entrada.usuario_destino_id and activo) then raise exception 'ENTRADA_NO_APTA'; end if;
    update public.entradas set estado='usada' where id=v_entrada.id;
  end if;
  -- Una corrección o borrado NO devuelve el derecho de ingreso de una entrada usada.
  update public.registros_acceso set resultado=p_resultado::public.resultado_acceso,observacion=coalesce(p_observacion,''),eliminado=p_eliminar,version=version+1 where id=p_id returning * into v_after;
  insert into public.auditoria_accesos(registro_id,actor_id,motivo,antes,despues) values(p_id,auth.uid(),btrim(p_motivo),to_jsonb(v_reg),to_jsonb(v_after));
  return true;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.reportar_acceso(p_id integer, p_descripcion text, p_solicitud uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_evento integer; v_id integer; v_previo public.reportes_acceso%rowtype;
begin
  select t.evento_id into v_evento from public.registros_acceso a join public.entradas en on en.id=a.entrada_id
    join public.tipos_ticket t on t.id=en.tipo_ticket_id where a.id=p_id and a.supervisor_id=auth.uid();
  if not found or not public.qpass_autorizado_evento(v_evento,array['supervisor']) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if p_solicitud is null or length(btrim(coalesce(p_descripcion,''))) not between 5 and 2000 then raise exception 'DATOS_INVALIDOS'; end if;
  insert into public.reportes_acceso(registro_acceso_id,usuario_id,descripcion,solicitud_id)
    values(p_id,auth.uid(),btrim(p_descripcion),p_solicitud) on conflict(usuario_id,solicitud_id) do nothing returning id into v_id;
  if v_id is null then
    select * into v_previo from public.reportes_acceso where usuario_id=auth.uid() and solicitud_id=p_solicitud;
    if v_previo.registro_acceso_id<>p_id or v_previo.descripcion<>btrim(p_descripcion) then raise exception 'SOLICITUD_REUTILIZADA'; end if;
    return v_previo.id;
  end if;
  return v_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.incrementar_version_edicion()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin new.version_edicion:=old.version_edicion+1; return new; end; $function$
;

CREATE OR REPLACE FUNCTION public.devd_negocio_autorizado(p_evento integer, p_negocio integer)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists(select 1 from public.usuarios u
    join public.asignaciones_staff s on s.usuario_id=u.id and s.rol_staff='ayudante'
    join public.ayudantes a on a.usuario_id=u.id and a.activo
    join public.negocios n on n.id=a.negocio_id and n.estado
    join public.negocios_eventos ne on ne.negocio_id=n.id and ne.evento_id=s.evento_id and ne.activo
    where u.id=auth.uid() and u.activo and u.rol='ayudante'
      and s.evento_id=p_evento and n.id=p_negocio);
$function$
;

CREATE OR REPLACE FUNCTION public.guardar_evento_completo(p_evento_id integer, p_organizador_id uuid, p_estado estado_evento, p_datos jsonb, p_tickets jsonb)
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
declare
  v_id integer;
  t    jsonb;
begin
  if p_evento_id is not null then
    perform id from public.eventos where id=p_evento_id for update;
    if not found then raise exception 'Evento no encontrado o sin permisos.'; end if;
    if not exists(select 1 from public.eventos where id=p_evento_id and version_edicion::text=p_datos->>'version_edicion') then
      raise exception 'El evento cambio mientras lo editabas. Recarga antes de guardar.';
    end if;
    perform id from public.tipos_ticket where evento_id=p_evento_id order by id for update;
    for t in select * from jsonb_array_elements(p_tickets) loop
      if t->>'id' is not null and not exists(select 1 from public.tipos_ticket where id=(t->>'id')::integer and evento_id=p_evento_id and version_edicion::text=t->>'version_edicion') then
        raise exception 'Los tickets o el cupo cambiaron mientras editabas. Recarga antes de guardar.';
      end if;
    end loop;
  end if;
  if p_evento_id is null then
    if p_organizador_id is null or p_estado is null then
      raise exception 'Faltan el organizador o el estado del evento.';
    end if;
    insert into eventos (organizador_id, categoria_id, titulo, descripcion, foto_url, ubicacion,
                         mapa_url, fecha_evento, fecha_fin, tipo_acceso, estado)
    values (p_organizador_id, nullif(p_datos->>'categoria_id','')::integer, p_datos->>'titulo',
            nullif(p_datos->>'descripcion',''), nullif(p_datos->>'foto_url',''), p_datos->>'ubicacion',
            nullif(p_datos->>'mapa_url',''), (p_datos->>'fecha_evento')::timestamptz,
            (p_datos->>'fecha_fin')::timestamptz, (p_datos->>'tipo_acceso')::tipo_acceso_evento, p_estado)
    returning id into v_id;
  else
    update eventos set
      categoria_id = nullif(p_datos->>'categoria_id','')::integer,
      titulo       = p_datos->>'titulo',
      descripcion  = nullif(p_datos->>'descripcion',''),
      foto_url     = nullif(p_datos->>'foto_url',''),
      ubicacion    = p_datos->>'ubicacion',
      mapa_url     = nullif(p_datos->>'mapa_url',''),
      fecha_evento = (p_datos->>'fecha_evento')::timestamptz,
      fecha_fin    = (p_datos->>'fecha_fin')::timestamptz,
      tipo_acceso  = (p_datos->>'tipo_acceso')::tipo_acceso_evento,
      estado       = coalesce(p_estado, estado)
    where id = p_evento_id
    returning id into v_id;
    if v_id is null then
      raise exception 'Evento no encontrado o sin permisos para editarlo.';
    end if;
  end if;

  -- quita los tickets que ya no vienen (si tienen ventas, la FK lo impide y todo se revierte)
  delete from tipos_ticket
  where evento_id = v_id
    and id not in (select (x->>'id')::integer from jsonb_array_elements(p_tickets) x where x->>'id' is not null);

  for t in select * from jsonb_array_elements(p_tickets) loop
    if t->>'id' is not null then
      update tipos_ticket set
        nombre = t->>'nombre',
        descripcion = nullif(t->>'descripcion',''),
        precio = (t->>'precio')::numeric,
        cantidad_disponible = (t->>'cantidad_disponible')::integer,
        limite_por_usuario = (t->>'limite_por_usuario')::integer
      where id = (t->>'id')::integer and evento_id = v_id;
    else
      insert into tipos_ticket (evento_id, nombre, descripcion, precio, cantidad_disponible, limite_por_usuario)
      values (v_id, t->>'nombre', nullif(t->>'descripcion',''), (t->>'precio')::numeric,
              (t->>'cantidad_disponible')::integer, (t->>'limite_por_usuario')::integer);
    end if;
  end loop;

  return v_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.comprar_entradas_terceros_prueba(p_evento_id text, p_lineas jsonb, p_correo_destino text, p_solicitud_id uuid, p_resultado text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_uid uuid := auth.uid();
  v_correo text := lower(btrim(coalesce(p_correo_destino,'')));
  v_destino uuid;
  v_respuesta jsonb;
  v_seleccion jsonb;
  v_usuario record;
  v_coincidencias integer := 0;
  v_compra_id public.compras.id%type;
  v_entradas bigint;
begin
  if v_uid is null then raise exception 'NO_AUTH'; end if;
  -- SHARE también serializa desactivaciones mientras se concreta la compra.
  perform id from public.usuarios where id=v_uid and activo for share;
  if not found then raise exception 'CUENTA_INACTIVA'; end if;
  if p_solicitud_id is null or p_resultado is null or p_resultado not in ('aprobado','rechazado','vencido') then
    raise exception 'PRUEBA_INVALIDA';
  end if;
  if p_lineas is null or jsonb_typeof(p_lineas)<>'array' then raise exception 'LINEAS_INVALIDAS'; end if;

  -- Mismo orden/clave de bloqueo y selección que el contrato de Dev A.
  -- Recuperar una respuesta previa ANTES de revalidar cupo/fecha/destinatario.
  perform pg_advisory_xact_lock(hashtextextended(v_uid::text || ':' || p_solicitud_id::text,0));
  v_seleccion := jsonb_build_object('evento',p_evento_id,'lineas',p_lineas,'destino',v_correo,'resultado',p_resultado);
  select seleccion,respuesta into v_seleccion,v_respuesta
    from public.intentos_compra_prueba where usuario_id=v_uid and solicitud_id=p_solicitud_id;
  if found then
    if v_seleccion <> jsonb_build_object('evento',p_evento_id,'lineas',p_lineas,'destino',v_correo,'resultado',p_resultado) then
      raise exception 'SOLICITUD_REUTILIZADA';
    end if;
    if v_respuesta ? 'destinatario' and v_respuesta->>'destinatario' is not null then
      v_respuesta := jsonb_set(v_respuesta,'{destinatario}','"Otra persona"'::jsonb);
    end if;
    return v_respuesta;
  end if;

  if jsonb_array_length(p_lineas) not between 1 and 10 then raise exception 'LINEAS_INVALIDAS'; end if;
  if exists(select 1 from jsonb_array_elements(p_lineas) l where
    jsonb_typeof(l->'tipo_ticket_id') is distinct from 'string'
    or length(l->>'tipo_ticket_id') not between 1 and 64
    or jsonb_typeof(l->'cantidad') is distinct from 'number'
    or case when (l->>'cantidad') ~ '^[0-9]{1,3}$' then (l->>'cantidad')::integer else 0 end not between 1 and 10
  ) or (select count(distinct l->>'tipo_ticket_id') from jsonb_array_elements(p_lineas) l) <> jsonb_array_length(p_lineas) then
    raise exception 'LINEAS_INVALIDAS';
  end if;
  v_destino := v_uid;
  if p_correo_destino is not null and v_correo='' then raise exception 'CORREO_INVALIDO'; end if;
  if v_correo<>'' then
    if length(v_correo)>254 or v_correo !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'CORREO_INVALIDO'; end if;
    -- C busca lower(correo) sin filtrar activo. Contar TODAS las coincidencias,
    -- incluso inactivas, y bloquear las filas existentes. No asumir unicidad.
    for v_usuario in select id,activo from public.usuarios
      where lower(correo)=v_correo order by id for share
    loop
      v_coincidencias := v_coincidencias + 1;
      v_destino := v_usuario.id;
      if v_usuario.activo is distinct from true then raise exception 'DESTINATARIO_NO_VALIDO'; end if;
    end loop;
    if v_coincidencias<>1 then raise exception 'DESTINATARIO_NO_VALIDO'; end if;
    if v_destino=v_uid then raise exception 'DESTINATARIO_ES_COMPRADOR'; end if;
  end if;
  if not exists(select 1 from public.eventos where id::text=p_evento_id and estado='publicado' and (fecha_fin is null or fecha_fin>now())) then
    raise exception 'EVENTO_NO_DISPONIBLE';
  end if;
  if exists(select 1 from jsonb_array_elements(p_lineas) l where not exists(
    select 1 from public.tipos_ticket t where t.id::text=l->>'tipo_ticket_id' and t.evento_id::text=p_evento_id
  )) then raise exception 'TIPO_INVALIDO'; end if;
  -- A conserva aprobado/rechazado/vencido, respuesta persistida y transacción.
  -- C conserva precios/cargos, cupo atómico y límite por comprador.
  v_respuesta := public.comprar_entradas_prueba(p_evento_id,p_lineas,nullif(v_correo,''),p_solicitud_id,p_resultado);
  if p_resultado='aprobado' then
    -- Una fila nueva con el mismo correo podría aparecer después de la búsqueda.
    -- No bloqueamos toda usuarios ni cambiamos C: verificamos su resultado ANTES
    -- de devolver/confirmar. RAISE revierte compra, entradas, cupo e intento de A.
    select id into v_compra_id from public.compras
      where id::text=(v_respuesta->>'compra_id') and comprador_id=v_uid and estado_pago='confirmado';
    if not found then raise exception 'COMPRA_INCONSISTENTE'; end if;
    select count(*) into v_entradas from public.entradas where compra_id=v_compra_id;
    if v_entradas=0 or v_entradas<>(select sum((l->>'cantidad')::integer) from jsonb_array_elements(p_lineas) l)
      or exists(select 1 from public.entradas where compra_id=v_compra_id and usuario_destino_id is distinct from v_destino) then
      raise exception 'DESTINATARIO_NO_COINCIDE';
    end if;
  end if;
  if v_respuesta ? 'destinatario' and v_respuesta->>'destinatario' is not null then
    v_respuesta := jsonb_set(v_respuesta,'{destinatario}','"Otra persona"'::jsonb);
  end if;
  return v_respuesta;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.editar_negocio(p_negocio integer, p_nombre text, p_descripcion text, p_estado boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_nombre text := btrim(p_nombre);
begin
  if not public.devc_dueno_activo() then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if p_negocio is null or v_nombre is null or length(v_nombre) < 1
     or length(v_nombre) > 120 or p_estado is null then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  update public.negocios
    set nombre = v_nombre, descripcion = p_descripcion, estado = p_estado
    where id = p_negocio and dueno_id = auth.uid();
  if not found then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.consultar_compra_propia(p_compra_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare c public.compras%rowtype;
begin
 if not public.qpass_cliente_activo() then return null; end if;
 select * into c from public.compras where id::text=p_compra_id and comprador_id=auth.uid();
 if not found then return null; end if;
 return jsonb_build_object('id',c.id::text,'subtotal',c.subtotal,'cargos_servicio',c.cargos_servicio,'total',c.total,
 'estado_pago',c.estado_pago,'metodo_pago',c.metodo_pago,'comprobante_url',null,'creado_en',c.creado_en,
 'para_terceros',exists(select 1 from public.entradas where compra_id=c.id and usuario_destino_id<>auth.uid()),
 'entradas',coalesce((select jsonb_agg(jsonb_build_object('id',en.id::text,'compra_id',en.compra_id::text,'estado',en.estado,'creado_en',en.creado_en,
   'tipo_ticket',jsonb_build_object('id',t.id::text,'nombre',coalesce(pl.nombre,t.nombre),'precio',pl.precio),
   'evento',jsonb_build_object('id',e.id::text,'titulo',e.titulo,'foto_url',e.foto_url,'ubicacion',e.ubicacion,'fecha_evento',e.fecha_evento,'fecha_fin',e.fecha_fin,'tipo_acceso',e.tipo_acceso)) order by en.id)
 from public.entradas en join public.tipos_ticket t on t.id=en.tipo_ticket_id join public.eventos e on e.id=t.evento_id
 left join public.pagos_entrada_qr p on p.compra_id=c.id left join public.pagos_entrada_qr_lineas pl on pl.pago_id=p.id and pl.ticket_ref=t.id
 where en.compra_id=c.id),'[]'::jsonb));
end $function$
;

CREATE OR REPLACE FUNCTION public.reportar_entrada_propia(p_entrada integer, p_descripcion text, p_solicitud uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_uid uuid := auth.uid();
  v_descripcion text := regexp_replace(coalesce(p_descripcion,''),'^[[:space:]]+|[[:space:]]+$','','g');
  v_id integer; v_previo public.reportes_entrada%rowtype; v_entrada record;
begin
  if v_uid is null then raise exception 'NO_AUTH' using errcode='42501'; end if;
  perform id from public.usuarios where id=v_uid and activo for share;
  if not found then raise exception 'CUENTA_INACTIVA' using errcode='42501'; end if;
  if p_entrada is null or p_entrada<1 or p_solicitud is null or length(v_descripcion) not between 5 and 2000 then
    raise exception 'DATOS_INVALIDOS' using errcode='22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('reporte-entrada:' || v_uid::text || ':' || p_solicitud::text,0));
  select * into v_previo from public.reportes_entrada where usuario_id=v_uid and solicitud_id=p_solicitud;
  if found then
    if v_previo.entrada_id is distinct from p_entrada or v_previo.descripcion is distinct from v_descripcion then
      raise exception 'SOLICITUD_REUTILIZADA' using errcode='22023';
    end if;
    return v_previo.id;
  end if;
  -- Comprador O destinatario; ninguna información QR se devuelve al navegador.
  -- Se admite reportar entradas usadas/reportadas/anuladas: reportar no las cambia.
  select en.id,en.estado,en.codigo_qr into v_entrada from public.entradas en
    join public.compras c on c.id=en.compra_id
    where en.id=p_entrada and c.estado_pago='confirmado'
      and (c.comprador_id=v_uid or en.usuario_destino_id=v_uid)
    -- Solo bloquear entrada: no tomar compra después de entrada, ya que A usa
    -- compra -> ticket -> entrada para registrar accesos/vincular manillas.
    for share of en;
  if not found then raise exception 'ENTRADA_NO_AUTORIZADA' using errcode='42501'; end if;
  insert into public.reportes_entrada(entrada_id,usuario_id,descripcion,estado,solicitud_id)
    values(p_entrada,v_uid,v_descripcion,'pendiente',p_solicitud) returning id into v_id;
  -- Detectar triggers heredados que intenten invalidar la entrada al reportar.
  if not exists(select 1 from public.entradas where id=p_entrada
    and estado is not distinct from v_entrada.estado and codigo_qr is not distinct from v_entrada.codigo_qr) then
    raise exception 'REPORTE_ALTERA_ENTRADA';
  end if;
  if not exists(select 1 from public.reportes_entrada where id=v_id and usuario_id=v_uid
    and entrada_id=p_entrada and descripcion=v_descripcion and estado='pendiente' and solicitud_id=p_solicitud) then
    raise exception 'REPORTE_INCONSISTENTE';
  end if;
  return v_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.consultar_catalogo_ayudante(p_evento integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_resultado jsonb;
begin
  if not exists(select 1 from public.usuarios where id=auth.uid() and activo and rol='ayudante')
    or not public.qpass_autorizado_evento(p_evento,array['ayudante']) then
    raise exception 'SIN_PERMISOS' using errcode='42501';
  end if;
  select jsonb_build_object('eventoId',p_evento,
    'negocios',coalesce((select jsonb_agg(jsonb_build_object('id',n.id::text,'nombre',n.nombre,
      'eventoId',p_evento) order by n.id) from public.negocios n
      where public.devd_negocio_autorizado(p_evento,n.id)),'[]'::jsonb),
    'productos',coalesce((select jsonb_agg(jsonb_build_object('id',p.id::text,
      'negocioId',p.negocio_id::text,'nombre',p.nombre,'precioEnPuntos',p.precio::text,
      'disponibleParaVenta',p.disponible and p.precio<>'NaN'::numeric) order by p.id)
      from public.productos p where public.devd_negocio_autorizado(p_evento,p.negocio_id)),'[]'::jsonb))
    into v_resultado;
  return v_resultado;
end $function$
;

CREATE OR REPLACE FUNCTION public.consultar_detalle_venta(p_evento integer, p_venta integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not public.devd_venta_visible(p_venta,p_evento) then return null; end if;
  return public.devd_venta_dto(p_venta);
end $function$
;

CREATE OR REPLACE FUNCTION public.consultar_mis_reportes_entrada()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_uid uuid := auth.uid(); v_resultado jsonb;
begin
  if not exists(select 1 from public.usuarios where id=v_uid and activo) then
    raise exception 'SIN_PERMISOS' using errcode='42501';
  end if;
  select jsonb_build_object(
    'entradas',coalesce((select jsonb_agg(x order by x.id desc) from (
      select en.id,e.titulo as evento,t.nombre as tipo_entrada
      from public.entradas en join public.compras c on c.id=en.compra_id
        join public.tipos_ticket t on t.id=en.tipo_ticket_id join public.eventos e on e.id=t.evento_id
      where c.estado_pago='confirmado' and (c.comprador_id=v_uid or en.usuario_destino_id=v_uid)
      order by en.id desc limit 100
    ) x),'[]'::jsonb),
    'reportes',coalesce((select jsonb_agg(x order by x.creado_en desc,x.id desc) from (
      select r.id,r.entrada_id,r.descripcion,r.estado,r.creado_en,e.titulo as evento
      from public.reportes_entrada r join public.entradas en on en.id=r.entrada_id
        join public.tipos_ticket t on t.id=en.tipo_ticket_id join public.eventos e on e.id=t.evento_id
      join public.compras c on c.id=en.compra_id
      where r.usuario_id=v_uid and (c.comprador_id=v_uid or en.usuario_destino_id=v_uid)
      order by r.creado_en desc,r.id desc limit 100
    ) x),'[]'::jsonb)
  ) into v_resultado;
  return v_resultado;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.devd_mantener_reserva()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_antes numeric:=0; v_despues numeric:=0;
begin
  if current_setting('transaction_isolation')<>'read committed' then raise exception 'AISLAMIENTO_NO_SOPORTADO'; end if;
  if tg_op='UPDATE' then
    if new.usuario_id is distinct from old.usuario_id or new.evento_id is distinct from old.evento_id then raise exception 'RESERVA_IDENTIDAD_INMUTABLE'; end if;
    if old.liquidada_en is not null and new is distinct from old then raise exception 'SOLICITUD_YA_PROCESADA'; end if;
    if old.estado='rechazada' and new is distinct from old then raise exception 'SOLICITUD_YA_PROCESADA'; end if;
    if new.liquidada_en is not null and (new.estado<>'aprobada' or new.monto_solicitado is distinct from old.monto_solicitado) then raise exception 'LIQUIDACION_INVALIDA'; end if;
    if old.estado in ('en_revision','aprobada') and old.liquidada_en is null then v_antes:=old.monto_solicitado; end if;
  elsif new.liquidada_en is not null then raise exception 'LIQUIDACION_INVALIDA';
  end if;
  if new.monto_solicitado='NaN'::numeric then raise exception 'MONTO_INVALIDO'; end if;
  if new.estado in ('en_revision','aprobada') and new.liquidada_en is null then v_despues:=new.monto_solicitado; end if;
  if v_despues<>v_antes then
    update public.saldos_puntos set reservado=reservado+v_despues-v_antes
    where usuario_id=new.usuario_id and evento_id=new.evento_id and reservado+v_despues-v_antes between 0 and saldo;
    if not found then raise exception 'SALDO_INSUFICIENTE_PARA_RESERVA'; end if;
  end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.devd_impedir_borrado_financiero()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin raise exception 'HISTORICO_FINANCIERO_INMUTABLE'; end $function$
;

CREATE OR REPLACE FUNCTION public.devd_proteger_saldo()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
  if new.usuario_id is distinct from old.usuario_id or new.evento_id is distinct from old.evento_id then
    raise exception 'SALDO_IDENTIDAD_INMUTABLE'; end if;
  -- Detectar escrituras accidentales fuera del trigger de reservas. La autoridad
  -- sigue en ACL/RLS: la profundidad de trigger NO es una credencial.
  if new.reservado is distinct from old.reservado and pg_trigger_depth()<>2 then
    raise exception 'RESERVADO_SOLO_POR_SOLICITUD'; end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.devd_venta_visible(p_venta integer, p_evento integer)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists(select 1 from public.ventas v join public.ayudantes a on a.id=v.ayudante_id
    where v.id=p_venta and v.evento_id=p_evento and v.confirmada_en is not null
      and v.cobrador_id=auth.uid() and a.usuario_id=auth.uid() and a.negocio_id=v.negocio_id
      and public.devd_negocio_autorizado(p_evento,v.negocio_id));
$function$
;

CREATE OR REPLACE FUNCTION public.devd_venta_dto(p_venta integer)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jsonb_build_object('id',v.id::text,'referencia','QV-'||v.id,'estado','confirmada',
    'fecha',to_char(v.creado_en at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
    'eventoId',v.evento_id,'negocioId',v.negocio_id::text,
    'ayudanteId',v.cobrador_id::text,'negocioNombreHistorico',v.negocio_nombre_historico,
    'total',v.total::text,'items',(select coalesce(jsonb_agg(jsonb_build_object(
      'productoId',i.producto_id::text,'nombreHistorico',i.producto_nombre_historico,
      'cantidad',i.cantidad,'precioUnitarioHistorico',i.precio_unitario::text,
      'subtotal',(i.cantidad*i.precio_unitario)::text) order by i.producto_id),'[]'::jsonb)
      from public.venta_items i where i.venta_id=v.id))
  from public.ventas v where v.id=p_venta;
$function$
;

CREATE OR REPLACE FUNCTION public.devd_validar_venta_confirmada(p_venta ventas)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_total numeric; v_items jsonb; v_respuesta jsonb; v_cantidad bigint;
begin
  if p_venta.confirmada_en is null then return; end if;
  if current_setting('transaction_isolation')<>'read committed' then raise exception 'AISLAMIENTO_NO_SOPORTADO'; end if;
  select count(*),sum(i.cantidad*i.precio_unitario),jsonb_agg(jsonb_build_object(
    'productoId',i.producto_id::text,'nombreHistorico',i.producto_nombre_historico,
    'cantidad',i.cantidad,'precioUnitarioHistorico',i.precio_unitario::text,
    'subtotal',(i.cantidad*i.precio_unitario)::text) order by i.producto_id)
    into v_cantidad,v_total,v_items from public.venta_items i where i.venta_id=p_venta.id;
  if v_cantidad=0 then raise exception 'VENTA_SIN_LINEAS'; end if;
  if p_venta.total is null or p_venta.total<0 or p_venta.total='NaN'::numeric
    or p_venta.total is distinct from v_total then raise exception 'VENTA_TOTAL_INCONSISTENTE'; end if;
  if exists(select 1 from public.venta_items i join public.productos p on p.id=i.producto_id
    where i.venta_id=p_venta.id and (i.cantidad<=0 or i.precio_unitario<0 or i.precio_unitario='NaN'::numeric
      or nullif(btrim(i.producto_nombre_historico),'') is null or p.negocio_id<>p_venta.negocio_id))
    or exists(select 1 from public.venta_items i where i.venta_id=p_venta.id group by producto_id having count(*)>1)
    or nullif(btrim(p_venta.negocio_nombre_historico),'') is null then
    raise exception 'VENTA_HISTORICO_INCONSISTENTE'; end if;
  v_respuesta:=jsonb_build_object('id',p_venta.id::text,'referencia','QV-'||p_venta.id,'estado','confirmada',
    'fecha',to_char(p_venta.creado_en at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.US"Z"'),
    'eventoId',p_venta.evento_id,'negocioId',p_venta.negocio_id::text,
    'ayudanteId',p_venta.cobrador_id::text,'negocioNombreHistorico',p_venta.negocio_nombre_historico,
    'total',p_venta.total::text,'items',v_items);
  if p_venta.respuesta is distinct from v_respuesta then raise exception 'VENTA_RESPUESTA_INCONSISTENTE'; end if;
end $function$
;

CREATE OR REPLACE FUNCTION public.devd_proteger_venta_confirmada()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_ids integer[]; v_padre record; v_bloqueadas integer:=0;
begin
  if current_setting('transaction_isolation')<>'read committed' then raise exception 'AISLAMIENTO_NO_SOPORTADO'; end if;
  if tg_table_name='ventas' then
    -- UPDATE/DELETE ya bloquean esta cabecera antes de llamar al trigger.
    if tg_op<>'INSERT' then
      if old.confirmada_en is not null then raise exception 'VENTA_CONFIRMADA_INMUTABLE'; end if;
      if tg_op='UPDATE' and new.id is distinct from old.id then raise exception 'VENTA_ID_INMUTABLE'; end if;
    end if;
    if tg_op<>'DELETE' then perform public.devd_validar_venta_confirmada(new); end if;
  else
    if tg_op='INSERT' then v_ids:=array[new.venta_id];
    elsif tg_op='DELETE' then v_ids:=array[old.venta_id];
    else v_ids:=array[old.venta_id,new.venta_id]; end if;
    -- Un mismo cerrojo por venta para INSERT/UPDATE/DELETE de líneas y confirmación.
    -- Si se mueve una línea, bloquear ambos padres por id ascendente.
    for v_padre in select id,confirmada_en from public.ventas where id=any(v_ids) order by id for update loop
      v_bloqueadas:=v_bloqueadas+1;
      if v_padre.confirmada_en is not null then raise exception 'VENTA_CONFIRMADA_INMUTABLE'; end if;
    end loop;
    if array_position(v_ids,null) is not null or v_bloqueadas<>(select count(distinct id) from unnest(v_ids) id) then
      raise exception 'VENTA_NO_ENCONTRADA' using errcode='23503'; end if;
  end if;
  if tg_op='DELETE' then return old; end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.devd_comprobar_venta_al_cierre()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_ids integer[]; v_venta public.ventas%rowtype;
begin
  if tg_table_name='ventas' then v_ids:=array[new.id];
  elsif tg_op='INSERT' then v_ids:=array[new.venta_id];
  elsif tg_op='DELETE' then v_ids:=array[old.venta_id];
  else v_ids:=array[old.venta_id,new.venta_id]; end if;
  for v_venta in select * from public.ventas where id=any(v_ids) order by id for update loop
    perform public.devd_validar_venta_confirmada(v_venta);
  end loop;
  return null;
end $function$
;

CREATE OR REPLACE FUNCTION public.crear_negocio(p_nombre text, p_descripcion text)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_negocio_id integer;
  v_evento_id  integer;
  v_nombre     text := btrim(p_nombre);
begin
  if not public.devc_dueno_activo() then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if v_nombre is null or length(v_nombre) < 1 or length(v_nombre) > 120 then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  -- El negocio se vincula al evento donde el admin asignó al propietario.
  select evento_id into v_evento_id
    from public.asignaciones_staff
    where usuario_id = auth.uid() and rol_staff = 'negocio';
  if not found then
    raise exception 'SIN_EVENTO_ASIGNADO';
  end if;
  insert into public.negocios (dueno_id, nombre, descripcion, estado)
    values (auth.uid(), v_nombre, p_descripcion, true)
    returning id into v_negocio_id;
  insert into public.negocios_eventos (negocio_id, evento_id, activo)
    values (v_negocio_id, v_evento_id, true);
  return v_negocio_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.eliminar_negocio(p_negocio integer)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_id integer;
begin
  if not public.devc_dueno_activo() then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if p_negocio is null then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  select id into v_id from public.negocios
    where id = p_negocio and dueno_id = auth.uid() for update;
  if not found then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if exists (select 1 from public.ventas where negocio_id = p_negocio) then
    raise exception 'NEGOCIO_CON_VENTAS';
  end if;
  -- negocios_eventos no tiene cascade desde negocios; se borra primero.
  delete from public.negocios_eventos where negocio_id = p_negocio;
  -- productos y ayudantes caen por ON DELETE CASCADE de negocios.
  delete from public.negocios where id = p_negocio;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.crear_producto(p_negocio integer, p_nombre text, p_descripcion text, p_precio numeric, p_disponible boolean)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_producto_id integer;
  v_nombre      text := btrim(p_nombre);
begin
  if not public.devc_dueno_activo() then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if p_negocio is null or v_nombre is null or length(v_nombre) < 1
     or length(v_nombre) > 120 or p_precio is null
     or p_precio = 'NaN'::numeric or p_precio < 0
     or p_precio != round(p_precio, 2) or p_disponible is null then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  if not exists (
    select 1 from public.negocios
    where id = p_negocio and dueno_id = auth.uid()
  ) then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  insert into public.productos (negocio_id, nombre, descripcion, precio, disponible)
    values (p_negocio, v_nombre, p_descripcion, p_precio, p_disponible)
    returning id into v_producto_id;
  return v_producto_id;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.editar_producto(p_producto integer, p_nombre text, p_descripcion text, p_precio numeric, p_disponible boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_nombre text := btrim(p_nombre);
begin
  if not public.devc_dueno_activo() then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if p_producto is null or v_nombre is null or length(v_nombre) < 1
     or length(v_nombre) > 120 or p_precio is null
     or p_precio = 'NaN'::numeric or p_precio < 0
     or p_precio != round(p_precio, 2) or p_disponible is null then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  update public.productos
    set nombre = v_nombre, descripcion = p_descripcion,
        precio = p_precio, disponible = p_disponible
    where id = p_producto
      and negocio_id in (
        select id from public.negocios where dueno_id = auth.uid()
      );
  if not found then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.eliminar_producto(p_producto integer)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_negocio_id integer;
begin
  if not public.devc_dueno_activo() then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if p_producto is null then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  select p.negocio_id into v_negocio_id
    from public.productos p
    where p.id = p_producto
      and exists (
        select 1 from public.negocios n
        where n.id = p.negocio_id and n.dueno_id = auth.uid()
      )
    for update;
  if not found then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if exists (select 1 from public.venta_items where producto_id = p_producto) then
    raise exception 'PRODUCTO_CON_VENTAS';
  end if;
  delete from public.productos where id = p_producto;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.vincular_ayudante(p_usuario uuid, p_negocios integer[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_evento_id integer;
begin
  if not public.devc_dueno_activo() then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if not exists (
    select 1 from public.ayudantes_altas_autorizadas
    where usuario_id = p_usuario and dueno_id = auth.uid()
  ) and not exists (
    select 1 from public.ayudantes a join public.negocios n on n.id = a.negocio_id
    where a.usuario_id = p_usuario and n.dueno_id = auth.uid()
  ) then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if p_negocios is null or array_length(p_negocios, 1) is null then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  -- Todos los negocios deben ser del dueño.
  if exists (
    select 1 from unnest(p_negocios) as pid
    where not exists (
      select 1 from public.negocios where id = pid and dueno_id = auth.uid()
    )
  ) then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  -- El usuario destino debe existir, estar activo y tener rol 'ayudante'.
  if not exists (
    select 1 from public.usuarios
    where id = p_usuario and activo and rol = 'ayudante'
  ) then
    raise exception 'USUARIO_NO_AYUDANTE';
  end if;
  -- El destino no puede tener filas de ayudantes de OTRO dueño.
  if exists (
    select 1 from public.ayudantes a
    join public.negocios n on n.id = a.negocio_id
    where a.usuario_id = p_usuario and n.dueno_id <> auth.uid()
  ) then
    raise exception 'AYUDANTE_DE_OTRO_DUENO';
  end if;
  -- Evento del dueño (asignaciones_staff con rol_staff = 'negocio').
  select evento_id into v_evento_id
    from public.asignaciones_staff
    where usuario_id = auth.uid() and rol_staff = 'negocio';
  if not found then
    raise exception 'SIN_EVENTO_ASIGNADO';
  end if;
  -- Si el destino ya tiene asignaciones_staff, debe coincidir con el evento del dueño.
  if exists (select 1 from public.asignaciones_staff where usuario_id = p_usuario) then
    if not exists (
      select 1 from public.asignaciones_staff
      where usuario_id = p_usuario
        and evento_id = v_evento_id
        and rol_staff = 'ayudante'
    ) then
      raise exception 'AYUDANTE_CON_OTRO_EVENTO';
    end if;
  else
    insert into public.asignaciones_staff(usuario_id, evento_id, rol_staff)
    values(p_usuario, v_evento_id, 'ayudante')
    on conflict do nothing;
  end if;
  -- Registrar las vinculaciones; reactivar si ya existían.
  insert into public.ayudantes(negocio_id, usuario_id, activo)
  select pid, p_usuario, true from unnest(p_negocios) as pid
  on conflict (negocio_id, usuario_id) do update set activo = true;
  delete from public.ayudantes_altas_autorizadas where usuario_id = p_usuario and dueno_id = auth.uid();
end;
$function$
;

CREATE OR REPLACE FUNCTION public.editar_ayudante(p_usuario uuid, p_nombre text, p_negocios integer[], p_activo boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_nombre text := btrim(p_nombre);
begin
  if not public.devc_dueno_activo() then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  -- El destino debe tener al menos una fila en negocios del dueño.
  if not exists (
    select 1 from public.ayudantes a
    join public.negocios n on n.id = a.negocio_id
    where a.usuario_id = p_usuario and n.dueno_id = auth.uid()
  ) then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if v_nombre is null or length(v_nombre) < 1 or length(v_nombre) > 120 then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  if p_activo is null then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  -- p_negocios puede estar vacío solo si p_activo = false (desactivación total).
  if array_length(p_negocios, 1) is null and p_activo is distinct from false then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  -- Todos los negocios de p_negocios deben ser del dueño.
  if array_length(p_negocios, 1) is not null then
    if exists (
      select 1 from unnest(p_negocios) as pid
      where not exists (
        select 1 from public.negocios where id = pid and dueno_id = auth.uid()
      )
    ) then
      raise exception 'SIN_PERMISOS' using errcode = '42501';
    end if;
  end if;
  -- Actualizar nombre del ayudante.
  update public.usuarios set nombre = v_nombre where id = p_usuario;
  -- Negocios en p_negocios: upsert con activo = p_activo.
  if array_length(p_negocios, 1) is not null then
    insert into public.ayudantes(negocio_id, usuario_id, activo)
    select pid, p_usuario, p_activo from unnest(p_negocios) as pid
    on conflict (negocio_id, usuario_id) do update set activo = excluded.activo;
  end if;
  -- Negocios del dueño que no están en p_negocios: desactivar sin borrar.
  update public.ayudantes a
    set activo = false
    from public.negocios n
    where a.negocio_id = n.id
      and n.dueno_id = auth.uid()
      and a.usuario_id = p_usuario
      and not (a.negocio_id = any(coalesce(p_negocios, '{}'::integer[])));
end;
$function$
;

CREATE OR REPLACE FUNCTION public.eliminar_ayudante(p_usuario uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_ids integer[];
begin
  if not public.devc_dueno_activo() then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  -- Bloquear primero, luego recoger los ids sin FOR UPDATE.
  perform 1 from public.ayudantes a
    join public.negocios n on n.id = a.negocio_id
    where a.usuario_id = p_usuario and n.dueno_id = auth.uid()
    for update of a;
  select array_agg(a.id) into v_ids
    from public.ayudantes a
    join public.negocios n on n.id = a.negocio_id
    where a.usuario_id = p_usuario and n.dueno_id = auth.uid();
  if v_ids is null then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if exists (select 1 from public.ventas where ayudante_id = any(v_ids)) then
    raise exception 'AYUDANTE_CON_VENTAS';
  end if;
  delete from public.ayudantes where id = any(v_ids);
  -- Si no quedan filas de ayudante para ese usuario, eliminar su asignación.
  if not exists (select 1 from public.ayudantes where usuario_id = p_usuario) then
    delete from public.asignaciones_staff
      where usuario_id = p_usuario and rol_staff = 'ayudante';
  end if;
  -- La cuenta y la fila de usuarios NO se borran; eso es responsabilidad del servidor.
end;
$function$
;

CREATE OR REPLACE FUNCTION public.listar_ayudantes_dueno()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_result jsonb;
begin
  if not public.devc_dueno_activo() then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  -- CTE: una fila por usuario con activo y subarreglo de negocios del dueño.
  with filas as (
    select
      u.id                                                        as usuario_id,
      u.nombre,
      u.correo,
      bool_or(a.activo)                                           as activo,
      (
        select coalesce(jsonb_agg(
          jsonb_build_object('id', n2.id, 'nombre', n2.nombre, 'activo', a2.activo)
          order by n2.nombre
        ), '[]'::jsonb)
        from public.ayudantes a2
        join public.negocios n2 on n2.id = a2.negocio_id
        where a2.usuario_id = u.id and n2.dueno_id = auth.uid()
      )                                                           as negocios
    from public.usuarios u
    join public.ayudantes a on a.usuario_id = u.id
    join public.negocios n on n.id = a.negocio_id
    where n.dueno_id = auth.uid()
    group by u.id, u.nombre, u.correo
  )
  select coalesce(jsonb_agg(
    jsonb_build_object(
      'usuarioId', f.usuario_id,
      'nombre',    f.nombre,
      'correo',    f.correo,
      'activo',    f.activo,
      'negocios',  f.negocios
    )
    order by f.nombre
  ), '[]'::jsonb) into v_result
  from filas f;
  return v_result;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.crear_solicitud_devolucion(p_evento integer, p_monto numeric, p_qr_ruta text)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_plazo integer; v_fin timestamptz; v_saldo public.saldos_puntos%rowtype; v_previa public.solicitudes_devolucion%rowtype; v_id integer;
begin
  perform id from public.usuarios where id=auth.uid() and activo for share;
  if not found then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  if p_monto is null or p_monto<=0 or p_monto>99999999.99 or p_monto='NaN'::numeric or p_monto<>round(p_monto,2) then raise exception 'DATOS_INVALIDOS' using errcode='22023'; end if;
  if p_qr_ruta is null or p_qr_ruta not like auth.uid()::text||'/'||p_evento::text||'/%'
    or not exists(select 1 from storage.objects where bucket_id='devoluciones' and name=p_qr_ruta) then raise exception 'QR_INVALIDO'; end if;
  select * into v_saldo from public.saldos_puntos where usuario_id=auth.uid() and evento_id=p_evento for update;
  if not found then raise exception 'SIN_SALDO'; end if;
  select * into v_previa from public.solicitudes_devolucion where usuario_id=auth.uid() and evento_id=p_evento and qr_bancario_url=p_qr_ruta order by id limit 1;
  if found then
    if v_previa.monto_solicitado<>p_monto then raise exception 'SOLICITUD_REUTILIZADA'; end if;
    return v_previa.id;
  end if;
  select valor into v_plazo from public.devc_parametros where clave='plazo_devolucion_horas';
  if not found then raise exception 'PLAZO_NO_CONFIGURADO'; end if;
  select fecha_fin into v_fin from public.eventos where id=p_evento;
  if v_fin is null or now()<v_fin then raise exception 'EVENTO_NO_FINALIZADO'; end if;
  if now()>v_fin+v_plazo*interval '1 hour' then raise exception 'FUERA_DE_PLAZO'; end if;
  if exists(select 1 from public.solicitudes_devolucion where usuario_id=auth.uid() and evento_id=p_evento and estado in ('en_revision','aprobada') and liquidada_en is null) then raise exception 'SOLICITUD_PENDIENTE'; end if;
  if p_monto>v_saldo.saldo-v_saldo.reservado then raise exception 'SALDO_INSUFICIENTE'; end if;
  insert into public.solicitudes_devolucion(usuario_id,evento_id,monto_solicitado,qr_bancario_url,estado)
  values(auth.uid(),p_evento,p_monto,p_qr_ruta,'en_revision') returning id into v_id;
  return v_id;
end $function$
;

CREATE OR REPLACE FUNCTION public.devc_eventos_devolucion_cliente()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_plazo  integer;
  v_result jsonb;
begin
  if not exists (select 1 from public.usuarios where id = auth.uid() and activo) then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  select valor into v_plazo from public.devc_parametros where clave = 'plazo_devolucion_horas';
  select coalesce(jsonb_agg(
    jsonb_build_object(
      'eventoId',   e.id,
      'titulo',     e.titulo,
      'fechaFin',   e.fecha_fin,
      'saldo',      sp.saldo::text,
      'reservado',  sp.reservado::text,
      'disponible', (sp.saldo - sp.reservado)::text,
      'venceEn',    case when v_plazo is not null
                      then e.fecha_fin + (v_plazo * interval '1 hour')
                      else null end,
      'habilitado', (
        e.fecha_fin is not null
        and now() >= e.fecha_fin
        and v_plazo is not null
        and now() <= e.fecha_fin + (v_plazo * interval '1 hour')
      )
    )
    order by e.fecha_evento desc, e.id desc
  ), '[]'::jsonb) into v_result
  from public.saldos_puntos sp
  join public.eventos e on e.id = sp.evento_id
  where sp.usuario_id = auth.uid();
  return v_result;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.devc_eventos_encargado()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_rol    text;
  v_result jsonb;
begin
  select u.rol::text into v_rol from public.usuarios u where u.id = auth.uid() and u.activo;
  if v_rol is null or v_rol not in ('devolucion', 'admin') then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if v_rol = 'admin' then
    select coalesce(jsonb_agg(
      jsonb_build_object('id', e.id, 'titulo', e.titulo)
      order by e.fecha_evento desc, e.id desc
    ), '[]'::jsonb) into v_result
    from public.eventos e
    where e.estado = 'publicado';
  else
    select coalesce(jsonb_agg(
      jsonb_build_object('id', e.id, 'titulo', e.titulo)
      order by e.fecha_evento desc, e.id desc
    ), '[]'::jsonb) into v_result
    from public.asignaciones_staff a
    join public.eventos e on e.id = a.evento_id
    where a.usuario_id = auth.uid() and a.rol_staff = 'devolucion';
  end if;
  return v_result;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.listar_solicitudes_devolucion(p_evento integer, p_estado text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_result jsonb;
begin
  if not public.qpass_autorizado_evento(p_evento, array['devolucion']) then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if p_estado is null or p_estado not in ('', 'en_revision', 'aprobada', 'rechazada') then
    raise exception 'DATOS_INVALIDOS' using errcode = '22023';
  end if;
  select coalesce(jsonb_agg(
    jsonb_build_object(
      'id',          sd.id,
      'solicitante', u.nombre,
      'correo',      u.correo,
      'monto',       sd.monto_solicitado::text,
      'estado',      sd.estado,
      'creadoEn',    sd.creado_en,
      'qrRuta',      sd.qr_bancario_url
    )
    order by sd.creado_en asc, sd.id asc
  ), '[]'::jsonb) into v_result
  from public.solicitudes_devolucion sd
  join public.usuarios u on u.id = sd.usuario_id
  where sd.evento_id = p_evento
    and (p_estado = '' or sd.estado::text = p_estado);
  return v_result;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.rechazar_solicitud_devolucion(p_solicitud integer)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_sol public.solicitudes_devolucion%rowtype;
begin
  select * into v_sol
    from public.solicitudes_devolucion
    where id = p_solicitud
    for update;
  if not found then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if not public.qpass_autorizado_evento(v_sol.evento_id, array['devolucion']) then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  if v_sol.estado = 'rechazada' then return; end if;
  if v_sol.estado = 'aprobada' then
    raise exception 'SOLICITUD_YA_PROCESADA';
  end if;
  -- estado = en_revision; el trigger actualiza reservado al cambiar.
  update public.solicitudes_devolucion set estado = 'rechazada' where id = p_solicitud;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.devc_mis_solicitudes_devolucion()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_r jsonb;
begin
  if not exists(select 1 from public.usuarios where id=auth.uid() and activo) then raise exception 'SIN_PERMISOS' using errcode='42501'; end if;
  select coalesce(jsonb_agg(jsonb_build_object('id',s.id,'eventoId',s.evento_id,'evento',e.titulo,'monto',s.monto_solicitado::text,
    'estado',s.estado,'creadoEn',s.creado_en,'qrRuta',s.qr_bancario_url,'liquidada',s.liquidada_en is not null,'cancelada',s.cancelada_en is not null) order by s.id desc),'[]') into v_r
  from public.solicitudes_devolucion s join public.eventos e on e.id=s.evento_id where s.usuario_id=auth.uid();
  return v_r;
end $function$
;

CREATE OR REPLACE FUNCTION public.resumen_ventas_dueno()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_inicio timestamptz := date_trunc('month', now() at time zone 'America/La_Paz') at time zone 'America/La_Paz';
  v_fin timestamptz := (date_trunc('month', now() at time zone 'America/La_Paz') + interval '1 month') at time zone 'America/La_Paz';
  v_resultado jsonb;
begin
  if not public.devc_dueno_activo() then
    raise exception 'SIN_PERMISOS' using errcode = '42501';
  end if;
  select jsonb_build_object(
    'cantidadMes', count(*),
    'puntosMes', coalesce(sum(v.total), 0)::text
  ) into v_resultado
  from public.ventas v
  join public.negocios n on n.id = v.negocio_id
  where n.dueno_id = auth.uid()
    and v.confirmada_en is not null
    and v.creado_en >= v_inicio and v.creado_en < v_fin;
  -- Incluye ventas históricas de negocios/ayudantes desactivados; no se unen ítems.
  return v_resultado;
end;
$function$
;

CREATE UNIQUE INDEX IF NOT EXISTS eventos_pkey ON public.eventos USING btree (id);

CREATE INDEX IF NOT EXISTS idx_eventos_categoria ON public.eventos USING btree (categoria_id);

CREATE INDEX IF NOT EXISTS idx_eventos_fecha ON public.eventos USING btree (fecha_evento);

CREATE INDEX IF NOT EXISTS idx_eventos_titulo ON public.eventos USING gin (to_tsvector('spanish'::regconfig, (titulo)::text));

CREATE INDEX IF NOT EXISTS idx_eventos_estado_fecha ON public.eventos USING btree (estado, fecha_evento);

CREATE INDEX IF NOT EXISTS idx_eventos_carrusel ON public.eventos USING btree (fecha_evento) WHERE ((destacado_carrusel = true) AND (estado = 'publicado'::estado_evento));

CREATE INDEX IF NOT EXISTS idx_eventos_organizador ON public.eventos USING btree (organizador_id, estado);

CREATE UNIQUE INDEX IF NOT EXISTS solicitudes_organizador_pkey ON public.solicitudes_organizador USING btree (id);

CREATE INDEX IF NOT EXISTS idx_solicitudes_evento ON public.solicitudes_organizador USING btree (evento_id);

CREATE INDEX IF NOT EXISTS idx_solicitudes_usuario ON public.solicitudes_organizador USING btree (usuario_id, solicitado_en DESC);

CREATE UNIQUE INDEX IF NOT EXISTS lotes_qr_fisico_pkey ON public.lotes_qr_fisico USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS lotes_qr_solicitud_unica ON public.lotes_qr_fisico USING btree (solicitud_id);

CREATE UNIQUE INDEX IF NOT EXISTS saldos_puntos_pkey ON public.saldos_puntos USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS saldos_puntos_usuario_id_evento_id_key ON public.saldos_puntos USING btree (usuario_id, evento_id);

CREATE INDEX IF NOT EXISTS idx_saldos_usuario ON public.saldos_puntos USING btree (usuario_id);

CREATE UNIQUE INDEX IF NOT EXISTS compras_pkey ON public.compras USING btree (id);

CREATE INDEX IF NOT EXISTS idx_compras_comprador ON public.compras USING btree (comprador_id);

CREATE UNIQUE INDEX IF NOT EXISTS asignaciones_staff_pkey ON public.asignaciones_staff USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS asignaciones_staff_usuario_id_evento_id_rol_staff_key ON public.asignaciones_staff USING btree (usuario_id, evento_id, rol_staff);

CREATE UNIQUE INDEX IF NOT EXISTS asignaciones_staff_usuario_unico ON public.asignaciones_staff USING btree (usuario_id);

CREATE UNIQUE INDEX IF NOT EXISTS vinculos_qr_fisico_pkey ON public.vinculos_qr_fisico USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS vinculos_qr_fisico_codigo_qr_key ON public.vinculos_qr_fisico USING btree (codigo_qr);

CREATE UNIQUE INDEX IF NOT EXISTS manilla_por_entrada ON public.vinculos_qr_fisico USING btree (entrada_id) WHERE (entrada_id IS NOT NULL);

CREATE UNIQUE INDEX IF NOT EXISTS entradas_pkey ON public.entradas USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS entradas_codigo_qr_key ON public.entradas USING btree (codigo_qr);

CREATE INDEX IF NOT EXISTS idx_entradas_usuario_destino ON public.entradas USING btree (usuario_destino_id);

CREATE UNIQUE INDEX IF NOT EXISTS ux_entradas_codigo_qr ON public.entradas USING btree (codigo_qr);

CREATE UNIQUE INDEX IF NOT EXISTS reportes_entrada_pkey ON public.reportes_entrada USING btree (id);

CREATE INDEX IF NOT EXISTS idx_reportes_entrada_estado ON public.reportes_entrada USING btree (estado, creado_en DESC);

CREATE UNIQUE INDEX IF NOT EXISTS reportes_entrada_usuario_solicitud_unica ON public.reportes_entrada USING btree (usuario_id, solicitud_id);

CREATE UNIQUE INDEX IF NOT EXISTS solicitudes_devolucion_pkey ON public.solicitudes_devolucion USING btree (id);

CREATE INDEX IF NOT EXISTS devd_solicitudes_reservas ON public.solicitudes_devolucion USING btree (usuario_id, evento_id) WHERE (estado = ANY (ARRAY['en_revision'::estado_solicitud, 'aprobada'::estado_solicitud]));

CREATE UNIQUE INDEX IF NOT EXISTS usuarios_pkey ON public.usuarios USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS usuarios_correo_key ON public.usuarios USING btree (correo);

CREATE UNIQUE INDEX IF NOT EXISTS venta_items_pkey ON public.venta_items USING btree (id);

CREATE INDEX IF NOT EXISTS devd_items_venta ON public.venta_items USING btree (venta_id);

CREATE UNIQUE INDEX IF NOT EXISTS ventas_pkey ON public.ventas USING btree (id);

CREATE INDEX IF NOT EXISTS idx_ventas_evento ON public.ventas USING btree (evento_id);

CREATE UNIQUE INDEX IF NOT EXISTS devd_ventas_idempotencia ON public.ventas USING btree (cobrador_id, solicitud_id);

CREATE INDEX IF NOT EXISTS devd_ventas_historial ON public.ventas USING btree (ayudante_id, evento_id, creado_en DESC, id DESC) WHERE (confirmada_en IS NOT NULL);

CREATE UNIQUE INDEX IF NOT EXISTS intentos_compra_prueba_pkey ON public.intentos_compra_prueba USING btree (usuario_id, solicitud_id);

CREATE UNIQUE INDEX IF NOT EXISTS devb_conversion_pkey ON public.devb_conversion USING btree (evento_id);

CREATE UNIQUE INDEX IF NOT EXISTS devc_parametros_pkey ON public.devc_parametros USING btree (clave);

CREATE UNIQUE INDEX IF NOT EXISTS devb_movimientos_pkey ON public.devb_movimientos USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS devb_movimientos_actor_id_solicitud_key ON public.devb_movimientos USING btree (actor_id, solicitud);

CREATE UNIQUE INDEX IF NOT EXISTS recargas_pkey ON public.recargas USING btree (id);

CREATE INDEX IF NOT EXISTS idx_recargas_evento ON public.recargas USING btree (evento_id);

CREATE INDEX IF NOT EXISTS devb_recargas_historial ON public.recargas USING btree (recargador_id, evento_id, id DESC);

CREATE UNIQUE INDEX IF NOT EXISTS negocios_pkey ON public.negocios USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS productos_pkey ON public.productos USING btree (id);

CREATE INDEX IF NOT EXISTS devd_productos_negocio ON public.productos USING btree (negocio_id, id);

CREATE UNIQUE INDEX IF NOT EXISTS ayudantes_pkey ON public.ayudantes USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS ayudantes_negocio_id_usuario_id_key ON public.ayudantes USING btree (negocio_id, usuario_id);

CREATE UNIQUE INDEX IF NOT EXISTS devoluciones_pkey ON public.devoluciones USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS devb_liquidacion_unica ON public.devoluciones USING btree (solicitud_id) WHERE (solicitud_id IS NOT NULL);

CREATE INDEX IF NOT EXISTS devb_devoluciones_historial ON public.devoluciones USING btree (encargado_id, evento_id, id DESC);

CREATE UNIQUE INDEX IF NOT EXISTS reportes_recarga_pkey ON public.reportes_recarga USING btree (id);

CREATE INDEX IF NOT EXISTS idx_reportes_recarga_estado ON public.reportes_recarga USING btree (estado, creado_en DESC);

CREATE UNIQUE INDEX IF NOT EXISTS devb_reporte_solicitud ON public.reportes_recarga USING btree (usuario_id, solicitud_id);

CREATE INDEX IF NOT EXISTS accesos_historial ON public.registros_acceso USING btree (supervisor_id, registrado_en DESC);

CREATE UNIQUE INDEX IF NOT EXISTS registros_acceso_pkey ON public.registros_acceso USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS accesos_solicitud_unica ON public.registros_acceso USING btree (supervisor_id, solicitud_id);

CREATE UNIQUE INDEX IF NOT EXISTS auditoria_accesos_pkey ON public.auditoria_accesos USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS reporte_acceso_solicitud ON public.reportes_acceso USING btree (usuario_id, solicitud_id);

CREATE UNIQUE INDEX IF NOT EXISTS reportes_acceso_pkey ON public.reportes_acceso USING btree (id);

CREATE INDEX IF NOT EXISTS idx_reportes_acceso_estado ON public.reportes_acceso USING btree (estado, creado_en DESC);

CREATE UNIQUE INDEX IF NOT EXISTS tipos_ticket_pkey ON public.tipos_ticket USING btree (id);

CREATE INDEX IF NOT EXISTS idx_tipos_ticket_evento ON public.tipos_ticket USING btree (evento_id);

CREATE UNIQUE INDEX IF NOT EXISTS categorias_evento_pkey ON public.categorias_evento USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS uq_categorias_evento_nombre ON public.categorias_evento USING btree (lower((nombre)::text));

CREATE UNIQUE INDEX IF NOT EXISTS ayudantes_altas_autorizadas_pkey ON public.ayudantes_altas_autorizadas USING btree (usuario_id);

CREATE UNIQUE INDEX IF NOT EXISTS negocios_eventos_pkey ON public.negocios_eventos USING btree (negocio_id, evento_id);

CREATE UNIQUE INDEX IF NOT EXISTS pagos_entrada_qr_pkey ON public.pagos_entrada_qr USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS pagos_entrada_qr_compra_id_key ON public.pagos_entrada_qr USING btree (compra_id);


CREATE UNIQUE INDEX IF NOT EXISTS pagos_qr_referencia_unica ON public.pagos_entrada_qr USING btree (referencia) WHERE ((estado = 'confirmado'::text) AND (referencia IS NOT NULL));

CREATE INDEX IF NOT EXISTS pagos_qr_pendientes ON public.pagos_entrada_qr USING btree (estado, vence_en);

CREATE UNIQUE INDEX IF NOT EXISTS pagos_entrada_qr_lineas_pkey ON public.pagos_entrada_qr_lineas USING btree (id);

CREATE UNIQUE INDEX IF NOT EXISTS pagos_entrada_qr_lineas_pago_id_ticket_ref_key ON public.pagos_entrada_qr_lineas USING btree (pago_id, ticket_ref);

CREATE INDEX IF NOT EXISTS pagos_qr_lineas_ticket ON public.pagos_entrada_qr_lineas USING btree (ticket_id, pago_id);

CREATE TRIGGER evento_version BEFORE UPDATE ON public.eventos FOR EACH ROW EXECUTE FUNCTION incrementar_version_edicion();

CREATE TRIGGER trg_proteger_campos_evento BEFORE UPDATE ON public.eventos FOR EACH ROW EXECUTE FUNCTION proteger_campos_evento();

CREATE TRIGGER devd_saldo_claves BEFORE UPDATE ON public.saldos_puntos FOR EACH ROW EXECUTE FUNCTION devd_proteger_saldo();

CREATE TRIGGER devd_no_borrar_reservas BEFORE DELETE ON public.solicitudes_devolucion FOR EACH ROW EXECUTE FUNCTION devd_impedir_borrado_financiero();

CREATE TRIGGER devd_reserva BEFORE INSERT OR UPDATE ON public.solicitudes_devolucion FOR EACH ROW EXECUTE FUNCTION devd_mantener_reserva();

CREATE TRIGGER qpass_usuarios_proteger_campos BEFORE UPDATE ON public.usuarios FOR EACH ROW EXECUTE FUNCTION usuarios_proteger_campos();

CREATE CONSTRAINT TRIGGER devd_items_coherentes_al_cierre AFTER INSERT OR DELETE OR UPDATE ON public.venta_items DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION devd_comprobar_venta_al_cierre();

CREATE TRIGGER devd_items_inmutables BEFORE INSERT OR DELETE OR UPDATE ON public.venta_items FOR EACH ROW EXECUTE FUNCTION devd_proteger_venta_confirmada();

CREATE CONSTRAINT TRIGGER devd_venta_coherente_al_cierre AFTER INSERT OR UPDATE ON public.ventas DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION devd_comprobar_venta_al_cierre();

CREATE TRIGGER devd_venta_inmutable BEFORE INSERT OR DELETE OR UPDATE ON public.ventas FOR EACH ROW EXECUTE FUNCTION devd_proteger_venta_confirmada();

CREATE TRIGGER devb_movimiento_inmutable BEFORE DELETE OR UPDATE ON public.devb_movimientos FOR EACH ROW EXECUTE FUNCTION devb_inmutable();

CREATE TRIGGER devb_recarga_inmutable BEFORE DELETE OR UPDATE ON public.recargas FOR EACH ROW EXECUTE FUNCTION devb_inmutable();

CREATE TRIGGER devb_devolucion_inmutable BEFORE DELETE OR UPDATE ON public.devoluciones FOR EACH ROW EXECUTE FUNCTION devb_inmutable();

CREATE TRIGGER qpass_qr_proteger_cupo BEFORE DELETE OR UPDATE OF cantidad_disponible ON public.tipos_ticket FOR EACH ROW EXECUTE FUNCTION qpass_qr_proteger_cupo();

CREATE TRIGGER ticket_version BEFORE UPDATE ON public.tipos_ticket FOR EACH ROW EXECUTE FUNCTION incrementar_version_edicion();

CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION handle_new_user();

CREATE TRIGGER qpass_sincronizar_correo AFTER UPDATE OF email ON auth.users FOR EACH ROW EXECUTE FUNCTION sincronizar_correo_usuario();

alter table public."eventos" enable row level security;

alter table public."solicitudes_organizador" enable row level security;

alter table public."lotes_qr_fisico" enable row level security;

alter table public."saldos_puntos" enable row level security;

alter table public."compras" enable row level security;

alter table public."asignaciones_staff" enable row level security;

alter table public."vinculos_qr_fisico" enable row level security;

alter table public."entradas" enable row level security;

alter table public."reportes_entrada" enable row level security;

alter table public."solicitudes_devolucion" enable row level security;

alter table public."usuarios" enable row level security;

alter table public."venta_items" enable row level security;

alter table public."ventas" enable row level security;

alter table public."intentos_compra_prueba" enable row level security;

alter table public."devb_conversion" enable row level security;

alter table public."devc_parametros" enable row level security;

alter table public."devb_movimientos" enable row level security;

alter table public."recargas" enable row level security;

alter table public."negocios" enable row level security;

alter table public."productos" enable row level security;

alter table public."ayudantes" enable row level security;

alter table public."devoluciones" enable row level security;

alter table public."reportes_recarga" enable row level security;

alter table public."registros_acceso" enable row level security;

alter table public."auditoria_accesos" enable row level security;

alter table public."reportes_acceso" enable row level security;

alter table public."tipos_ticket" enable row level security;

alter table public."categorias_evento" enable row level security;

alter table public."ayudantes_altas_autorizadas" enable row level security;

alter table public."negocios_eventos" enable row level security;

alter table public."pagos_entrada_qr" enable row level security;

alter table public."pagos_entrada_qr_lineas" enable row level security;

create policy "usuarios pueden ver su propio perfil" on "public"."usuarios" as PERMISSIVE for SELECT to PUBLIC using ((auth.uid() = id));

create policy "usuarios pueden editar su propio perfil" on "public"."usuarios" as PERMISSIVE for UPDATE to PUBLIC using ((auth.uid() = id));

create policy "usuarios pueden insertar su propio perfil" on "public"."usuarios" as PERMISSIVE for INSERT to PUBLIC with check ((auth.uid() = id));

create policy "eventos_select_publicados" on "public"."eventos" as PERMISSIVE for SELECT to "anon", "authenticated" using ((estado = 'publicado'::estado_evento));

create policy "tipos_ticket_select_de_eventos_publicados" on "public"."tipos_ticket" as PERMISSIVE for SELECT to "anon", "authenticated" using ((EXISTS ( SELECT 1
   FROM eventos e
  WHERE ((e.id = tipos_ticket.evento_id) AND (e.estado = 'publicado'::estado_evento)))));

create policy "compras_select_propias" on "public"."compras" as PERMISSIVE for SELECT to "authenticated" using ((comprador_id = ( SELECT auth.uid() AS uid)));

create policy "categorias_evento_select_publico" on "public"."categorias_evento" as PERMISSIVE for SELECT to "anon", "authenticated" using ((estado = true));

create policy "eventos_admin_all" on "public"."eventos" as PERMISSIVE for ALL to "authenticated" using (es_admin()) with check (es_admin());

create policy "tipos_ticket_admin_all" on "public"."tipos_ticket" as PERMISSIVE for ALL to "authenticated" using (es_admin()) with check (es_admin());

create policy "solicitudes_admin_all" on "public"."solicitudes_organizador" as PERMISSIVE for ALL to "authenticated" using (es_admin()) with check (es_admin());

create policy "usuarios_select_admin" on "public"."usuarios" as PERMISSIVE for SELECT to "authenticated" using (es_admin());

create policy "eventos_img_lectura_publica" on "storage"."objects" as PERMISSIVE for SELECT to PUBLIC using ((bucket_id = 'eventos'::text));

create policy "eventos_img_subir" on "storage"."objects" as PERMISSIVE for INSERT to "authenticated" with check (((bucket_id = 'eventos'::text) AND (((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text) OR es_admin())));

create policy "eventos_img_editar" on "storage"."objects" as PERMISSIVE for UPDATE to "authenticated" using (((bucket_id = 'eventos'::text) AND (((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text) OR es_admin())));

create policy "eventos_img_borrar" on "storage"."objects" as PERMISSIVE for DELETE to "authenticated" using (((bucket_id = 'eventos'::text) AND (((storage.foldername(name))[1] = (( SELECT auth.uid() AS uid))::text) OR es_admin())));

create policy "categorias_evento_admin_all" on "public"."categorias_evento" as PERMISSIVE for ALL to "authenticated" using (es_admin()) with check (es_admin());

create policy "eventos_organizador_select" on "public"."eventos" as PERMISSIVE for SELECT to "authenticated" using ((organizador_id = ( SELECT auth.uid() AS uid)));

create policy "eventos_organizador_insert" on "public"."eventos" as PERMISSIVE for INSERT to "authenticated" with check (((organizador_id = ( SELECT auth.uid() AS uid)) AND (estado = 'pendiente_aprobacion'::estado_evento) AND (COALESCE(destacado_carrusel, false) = false)));

create policy "eventos_organizador_update" on "public"."eventos" as PERMISSIVE for UPDATE to "authenticated" using (((organizador_id = ( SELECT auth.uid() AS uid)) AND (estado = ANY (ARRAY['aprobado'::estado_evento, 'publicado'::estado_evento])))) with check ((organizador_id = ( SELECT auth.uid() AS uid)));

create policy "eventos_organizador_delete" on "public"."eventos" as PERMISSIVE for DELETE to "authenticated" using (((organizador_id = ( SELECT auth.uid() AS uid)) AND (NOT evento_tiene_entradas(id))));

create policy "tipos_ticket_organizador_all" on "public"."tipos_ticket" as PERMISSIVE for ALL to "authenticated" using ((EXISTS ( SELECT 1
   FROM eventos e
  WHERE ((e.id = tipos_ticket.evento_id) AND (e.organizador_id = ( SELECT auth.uid() AS uid)))))) with check ((EXISTS ( SELECT 1
   FROM eventos e
  WHERE ((e.id = tipos_ticket.evento_id) AND (e.organizador_id = ( SELECT auth.uid() AS uid))))));

create policy "solicitudes_organizador_select" on "public"."solicitudes_organizador" as PERMISSIVE for SELECT to "authenticated" using ((usuario_id = ( SELECT auth.uid() AS uid)));

create policy "solicitudes_organizador_insert" on "public"."solicitudes_organizador" as PERMISSIVE for INSERT to "authenticated" with check (((usuario_id = ( SELECT auth.uid() AS uid)) AND (estado = 'en_revision'::estado_solicitud) AND (revisado_por IS NULL) AND (revisado_en IS NULL) AND (evento_id IS NOT NULL) AND (EXISTS ( SELECT 1
   FROM eventos e
  WHERE ((e.id = solicitudes_organizador.evento_id) AND (e.organizador_id = ( SELECT auth.uid() AS uid)) AND (e.estado = 'pendiente_aprobacion'::estado_evento))))));

create policy "usuarios_update_admin" on "public"."usuarios" as PERMISSIVE for UPDATE to "authenticated" using (es_admin()) with check (es_admin());

create policy "usuarios_delete_admin" on "public"."usuarios" as PERMISSIVE for DELETE to "authenticated" using ((es_admin() AND (id <> ( SELECT auth.uid() AS uid))));

create policy "usuarios_select_propio" on "public"."usuarios" as PERMISSIVE for SELECT to "authenticated" using ((id = ( SELECT auth.uid() AS uid)));

create policy "devc_negocios_dueno" on "public"."negocios" as PERMISSIVE for SELECT to "authenticated" using (((dueno_id = auth.uid()) AND devc_dueno_activo()));

create policy "devc_productos_dueno" on "public"."productos" as PERMISSIVE for SELECT to "authenticated" using (devc_es_dueno(negocio_id));

create policy "usuarios_update_propio" on "public"."usuarios" as PERMISSIVE for UPDATE to "authenticated" using ((id = ( SELECT auth.uid() AS uid))) with check ((id = ( SELECT auth.uid() AS uid)));

create policy "asignaciones_admin_all" on "public"."asignaciones_staff" as PERMISSIVE for ALL to "authenticated" using (es_admin()) with check (es_admin());

create policy "asignaciones_select_propia" on "public"."asignaciones_staff" as PERMISSIVE for SELECT to "authenticated" using ((usuario_id = ( SELECT auth.uid() AS uid)));

create policy "accesos_foto_insert" on "storage"."objects" as PERMISSIVE for INSERT to "authenticated" with check (((bucket_id = 'accesos'::text) AND (split_part(name, '/'::text, 1) = (auth.uid())::text) AND qpass_autorizado_evento(
CASE
    WHEN (split_part(name, '/'::text, 2) ~ '^[0-9]{1,9}$'::text) THEN (split_part(name, '/'::text, 2))::integer
    ELSE NULL::integer
END, ARRAY['supervisor'::text])));

create policy "accesos_foto_select" on "storage"."objects" as PERMISSIVE for SELECT to "authenticated" using (((bucket_id = 'accesos'::text) AND qpass_autorizado_evento(
CASE
    WHEN (split_part(name, '/'::text, 2) ~ '^[0-9]{1,9}$'::text) THEN (split_part(name, '/'::text, 2))::integer
    ELSE NULL::integer
END, ARRAY['supervisor'::text])));

create policy "entradas_select_comprador_o_destinatario" on "public"."entradas" as PERMISSIVE for SELECT to "authenticated" using (((usuario_destino_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM usuarios
  WHERE ((usuarios.id = ( SELECT auth.uid() AS uid)) AND usuarios.activo)))));

create policy "devc_negocios_eventos_dueno" on "public"."negocios_eventos" as PERMISSIVE for SELECT to "authenticated" using (devc_es_dueno(negocio_id));

create policy "devd_entradas_destinatario_limite" on "public"."entradas" as RESTRICTIVE for SELECT to "authenticated" using (((usuario_destino_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM usuarios
  WHERE ((usuarios.id = ( SELECT auth.uid() AS uid)) AND usuarios.activo)))));

create policy "devd_reportes_lectura_propia" on "public"."reportes_entrada" as PERMISSIVE for SELECT to "authenticated" using (((usuario_id = ( SELECT auth.uid() AS uid)) AND (EXISTS ( SELECT 1
   FROM usuarios
  WHERE ((usuarios.id = ( SELECT auth.uid() AS uid)) AND usuarios.activo)))));

create policy "devd_negocios_select" on "public"."negocios" as PERMISSIVE for SELECT to "authenticated" using ((EXISTS ( SELECT 1
   FROM negocios_eventos ne
  WHERE ((ne.negocio_id = negocios.id) AND devd_negocio_autorizado(ne.evento_id, negocios.id)))));

create policy "devd_productos_select" on "public"."productos" as PERMISSIVE for SELECT to "authenticated" using ((EXISTS ( SELECT 1
   FROM negocios_eventos ne
  WHERE ((ne.negocio_id = productos.negocio_id) AND devd_negocio_autorizado(ne.evento_id, productos.negocio_id)))));

create policy "devd_ayudantes_select" on "public"."ayudantes" as PERMISSIVE for SELECT to "authenticated" using (((usuario_id = auth.uid()) AND activo AND (EXISTS ( SELECT 1
   FROM negocios_eventos ne
  WHERE ((ne.negocio_id = ayudantes.negocio_id) AND devd_negocio_autorizado(ne.evento_id, ayudantes.negocio_id))))));

create policy "devd_negocios_eventos_select" on "public"."negocios_eventos" as PERMISSIVE for SELECT to "authenticated" using (devd_negocio_autorizado(evento_id, negocio_id));

create policy "devc_devoluciones_insert" on "storage"."objects" as PERMISSIVE for INSERT to "authenticated" with check (((bucket_id = 'devoluciones'::text) AND (split_part(name, '/'::text, 1) = (auth.uid())::text)));

create policy "devc_devoluciones_select" on "storage"."objects" as PERMISSIVE for SELECT to "authenticated" using (((bucket_id = 'devoluciones'::text) AND ((split_part(name, '/'::text, 1) = (auth.uid())::text) OR qpass_autorizado_evento(
CASE
    WHEN (split_part(name, '/'::text, 2) ~ '^[0-9]{1,9}$'::text) THEN (split_part(name, '/'::text, 2))::integer
    ELSE NULL::integer
END, ARRAY['devolucion'::text]))));

create policy "devb_evidencias_insert" on "storage"."objects" as PERMISSIVE for INSERT to "authenticated" with check (((bucket_id = 'devb-evidencias'::text) AND (split_part(name, '/'::text, 1) = (auth.uid())::text) AND (name ~ '^[0-9a-f-]{36}/[1-9][0-9]{0,8}/[0-9a-f-]{36}/(comprobante|foto)\.(png|jpg|webp)$'::text) AND qpass_autorizado_evento(
CASE
    WHEN (split_part(name, '/'::text, 2) ~ '^[1-9][0-9]{0,8}$'::text) THEN (split_part(name, '/'::text, 2))::integer
    ELSE NULL::integer
END, ARRAY['devolucion'::text])));

create policy "devb_evidencias_select" on "storage"."objects" as PERMISSIVE for SELECT to "authenticated" using (((bucket_id = 'devb-evidencias'::text) AND (EXISTS ( SELECT 1
   FROM usuarios
  WHERE ((usuarios.id = auth.uid()) AND usuarios.activo AND (usuarios.rol = ANY (ARRAY['devolucion'::rol_usuario, 'admin'::rol_usuario]))))) AND (split_part(name, '/'::text, 1) = (auth.uid())::text) AND qpass_autorizado_evento(
CASE
    WHEN (split_part(name, '/'::text, 2) ~ '^[1-9][0-9]{0,8}$'::text) THEN (split_part(name, '/'::text, 2))::integer
    ELSE NULL::integer
END, ARRAY['devolucion'::text])));

create policy "compras_solo_cliente" on "public"."compras" as RESTRICTIVE for SELECT to "authenticated" using (qpass_cliente_activo());

create policy "entradas_solo_cliente" on "public"."entradas" as RESTRICTIVE for SELECT to "authenticated" using (qpass_cliente_activo());

create policy "comprobantes_pago_lectura" on "storage"."objects" as PERMISSIVE for SELECT to "authenticated" using (((bucket_id = 'comprobantes-pago'::text) AND qpass_cliente_activo() AND ((storage.foldername(name))[1] = (auth.uid())::text)));

grant usage on schema public to anon, authenticated, service_role;

grant INSERT on table public."lotes_qr_fisico" to "service_role";

grant SELECT on table public."lotes_qr_fisico" to "service_role";

grant UPDATE on table public."lotes_qr_fisico" to "service_role";

grant DELETE on table public."lotes_qr_fisico" to "service_role";

grant TRUNCATE on table public."lotes_qr_fisico" to "service_role";

grant REFERENCES on table public."lotes_qr_fisico" to "service_role";

grant TRIGGER on table public."lotes_qr_fisico" to "service_role";

grant INSERT on table public."asignaciones_staff" to "anon";

grant SELECT on table public."asignaciones_staff" to "anon";

grant UPDATE on table public."asignaciones_staff" to "anon";

grant DELETE on table public."asignaciones_staff" to "anon";

grant TRUNCATE on table public."asignaciones_staff" to "anon";

grant REFERENCES on table public."asignaciones_staff" to "anon";

grant TRIGGER on table public."asignaciones_staff" to "anon";

grant INSERT on table public."asignaciones_staff" to "authenticated";

grant SELECT on table public."asignaciones_staff" to "authenticated";

grant UPDATE on table public."asignaciones_staff" to "authenticated";

grant DELETE on table public."asignaciones_staff" to "authenticated";

grant TRUNCATE on table public."asignaciones_staff" to "authenticated";

grant REFERENCES on table public."asignaciones_staff" to "authenticated";

grant TRIGGER on table public."asignaciones_staff" to "authenticated";

grant INSERT on table public."asignaciones_staff" to "service_role";

grant SELECT on table public."asignaciones_staff" to "service_role";

grant UPDATE on table public."asignaciones_staff" to "service_role";

grant DELETE on table public."asignaciones_staff" to "service_role";

grant TRUNCATE on table public."asignaciones_staff" to "service_role";

grant REFERENCES on table public."asignaciones_staff" to "service_role";

grant TRIGGER on table public."asignaciones_staff" to "service_role";

grant SELECT on table public."compras" to "authenticated";

grant TRUNCATE on table public."compras" to "authenticated";

grant REFERENCES on table public."compras" to "authenticated";

grant TRIGGER on table public."compras" to "authenticated";

grant INSERT on table public."compras" to "service_role";

grant SELECT on table public."compras" to "service_role";

grant UPDATE on table public."compras" to "service_role";

grant DELETE on table public."compras" to "service_role";

grant TRUNCATE on table public."compras" to "service_role";

grant REFERENCES on table public."compras" to "service_role";

grant TRIGGER on table public."compras" to "service_role";

grant SELECT on table public."entradas" to "authenticated";

grant INSERT on table public."entradas" to "service_role";

grant SELECT on table public."entradas" to "service_role";

grant UPDATE on table public."entradas" to "service_role";

grant DELETE on table public."entradas" to "service_role";

grant TRUNCATE on table public."entradas" to "service_role";

grant REFERENCES on table public."entradas" to "service_role";

grant TRIGGER on table public."entradas" to "service_role";

grant INSERT on table public."eventos" to "anon";

grant SELECT on table public."eventos" to "anon";

grant UPDATE on table public."eventos" to "anon";

grant DELETE on table public."eventos" to "anon";

grant TRUNCATE on table public."eventos" to "anon";

grant REFERENCES on table public."eventos" to "anon";

grant TRIGGER on table public."eventos" to "anon";

grant INSERT on table public."eventos" to "authenticated";

grant SELECT on table public."eventos" to "authenticated";

grant UPDATE on table public."eventos" to "authenticated";

grant DELETE on table public."eventos" to "authenticated";

grant TRUNCATE on table public."eventos" to "authenticated";

grant REFERENCES on table public."eventos" to "authenticated";

grant TRIGGER on table public."eventos" to "authenticated";

grant INSERT on table public."eventos" to "service_role";

grant SELECT on table public."eventos" to "service_role";

grant UPDATE on table public."eventos" to "service_role";

grant DELETE on table public."eventos" to "service_role";

grant TRUNCATE on table public."eventos" to "service_role";

grant REFERENCES on table public."eventos" to "service_role";

grant TRIGGER on table public."eventos" to "service_role";

grant INSERT on table public."reportes_entrada" to "service_role";

grant SELECT on table public."reportes_entrada" to "service_role";

grant UPDATE on table public."reportes_entrada" to "service_role";

grant DELETE on table public."reportes_entrada" to "service_role";

grant TRUNCATE on table public."reportes_entrada" to "service_role";

grant REFERENCES on table public."reportes_entrada" to "service_role";

grant TRIGGER on table public."reportes_entrada" to "service_role";

grant INSERT on table public."saldos_puntos" to "service_role";

grant SELECT on table public."saldos_puntos" to "service_role";

grant UPDATE on table public."saldos_puntos" to "service_role";

grant DELETE on table public."saldos_puntos" to "service_role";

grant TRUNCATE on table public."saldos_puntos" to "service_role";

grant REFERENCES on table public."saldos_puntos" to "service_role";

grant TRIGGER on table public."saldos_puntos" to "service_role";

grant INSERT on table public."solicitudes_devolucion" to "service_role";

grant SELECT on table public."solicitudes_devolucion" to "service_role";

grant UPDATE on table public."solicitudes_devolucion" to "service_role";

grant DELETE on table public."solicitudes_devolucion" to "service_role";

grant TRUNCATE on table public."solicitudes_devolucion" to "service_role";

grant REFERENCES on table public."solicitudes_devolucion" to "service_role";

grant TRIGGER on table public."solicitudes_devolucion" to "service_role";

grant INSERT on table public."ayudantes" to "service_role";

grant SELECT on table public."ayudantes" to "service_role";

grant UPDATE on table public."ayudantes" to "service_role";

grant DELETE on table public."ayudantes" to "service_role";

grant TRUNCATE on table public."ayudantes" to "service_role";

grant REFERENCES on table public."ayudantes" to "service_role";

grant TRIGGER on table public."ayudantes" to "service_role";

grant SELECT on table public."ayudantes" to "authenticated";

grant INSERT on table public."devb_conversion" to "service_role";

grant SELECT on table public."devb_conversion" to "service_role";

grant UPDATE on table public."devb_conversion" to "service_role";

grant DELETE on table public."devb_conversion" to "service_role";

grant TRUNCATE on table public."devb_conversion" to "service_role";

grant REFERENCES on table public."devb_conversion" to "service_role";

grant TRIGGER on table public."devb_conversion" to "service_role";

grant INSERT on table public."devb_movimientos" to "service_role";

grant SELECT on table public."devb_movimientos" to "service_role";

grant UPDATE on table public."devb_movimientos" to "service_role";

grant DELETE on table public."devb_movimientos" to "service_role";

grant TRUNCATE on table public."devb_movimientos" to "service_role";

grant REFERENCES on table public."devb_movimientos" to "service_role";

grant TRIGGER on table public."devb_movimientos" to "service_role";

grant INSERT on table public."devc_parametros" to "service_role";

grant SELECT on table public."devc_parametros" to "service_role";

grant UPDATE on table public."devc_parametros" to "service_role";

grant DELETE on table public."devc_parametros" to "service_role";

grant TRUNCATE on table public."devc_parametros" to "service_role";

grant REFERENCES on table public."devc_parametros" to "service_role";

grant TRIGGER on table public."devc_parametros" to "service_role";

grant INSERT on table public."auditoria_accesos" to "service_role";

grant SELECT on table public."auditoria_accesos" to "service_role";

grant UPDATE on table public."auditoria_accesos" to "service_role";

grant DELETE on table public."auditoria_accesos" to "service_role";

grant TRUNCATE on table public."auditoria_accesos" to "service_role";

grant REFERENCES on table public."auditoria_accesos" to "service_role";

grant TRIGGER on table public."auditoria_accesos" to "service_role";

grant INSERT on table public."ayudantes_altas_autorizadas" to "service_role";

grant INSERT on table public."categorias_evento" to "anon";

grant SELECT on table public."categorias_evento" to "anon";

grant UPDATE on table public."categorias_evento" to "anon";

grant DELETE on table public."categorias_evento" to "anon";

grant TRUNCATE on table public."categorias_evento" to "anon";

grant REFERENCES on table public."categorias_evento" to "anon";

grant TRIGGER on table public."categorias_evento" to "anon";

grant INSERT on table public."categorias_evento" to "authenticated";

grant SELECT on table public."categorias_evento" to "authenticated";

grant UPDATE on table public."categorias_evento" to "authenticated";

grant DELETE on table public."categorias_evento" to "authenticated";

grant TRUNCATE on table public."categorias_evento" to "authenticated";

grant REFERENCES on table public."categorias_evento" to "authenticated";

grant TRIGGER on table public."categorias_evento" to "authenticated";

grant INSERT on table public."categorias_evento" to "service_role";

grant SELECT on table public."categorias_evento" to "service_role";

grant UPDATE on table public."categorias_evento" to "service_role";

grant DELETE on table public."categorias_evento" to "service_role";

grant TRUNCATE on table public."categorias_evento" to "service_role";

grant REFERENCES on table public."categorias_evento" to "service_role";

grant TRIGGER on table public."categorias_evento" to "service_role";

grant INSERT on table public."negocios_eventos" to "service_role";

grant SELECT on table public."negocios_eventos" to "service_role";

grant UPDATE on table public."negocios_eventos" to "service_role";

grant DELETE on table public."negocios_eventos" to "service_role";

grant TRUNCATE on table public."negocios_eventos" to "service_role";

grant REFERENCES on table public."negocios_eventos" to "service_role";

grant TRIGGER on table public."negocios_eventos" to "service_role";

grant SELECT on table public."negocios_eventos" to "authenticated";

grant INSERT on table public."devoluciones" to "service_role";

grant SELECT on table public."devoluciones" to "service_role";

grant UPDATE on table public."devoluciones" to "service_role";

grant DELETE on table public."devoluciones" to "service_role";

grant TRUNCATE on table public."devoluciones" to "service_role";

grant REFERENCES on table public."devoluciones" to "service_role";

grant TRIGGER on table public."devoluciones" to "service_role";

grant INSERT on table public."intentos_compra_prueba" to "service_role";

grant SELECT on table public."intentos_compra_prueba" to "service_role";

grant UPDATE on table public."intentos_compra_prueba" to "service_role";

grant DELETE on table public."intentos_compra_prueba" to "service_role";

grant TRUNCATE on table public."intentos_compra_prueba" to "service_role";

grant REFERENCES on table public."intentos_compra_prueba" to "service_role";

grant TRIGGER on table public."intentos_compra_prueba" to "service_role";

grant INSERT on table public."negocios" to "service_role";

grant SELECT on table public."negocios" to "service_role";

grant UPDATE on table public."negocios" to "service_role";

grant DELETE on table public."negocios" to "service_role";

grant TRUNCATE on table public."negocios" to "service_role";

grant REFERENCES on table public."negocios" to "service_role";

grant TRIGGER on table public."negocios" to "service_role";

grant SELECT on table public."negocios" to "authenticated";

grant INSERT on table public."pagos_entrada_qr" to "service_role";

grant SELECT on table public."pagos_entrada_qr" to "service_role";

grant UPDATE on table public."pagos_entrada_qr" to "service_role";

grant DELETE on table public."pagos_entrada_qr" to "service_role";

grant TRUNCATE on table public."pagos_entrada_qr" to "service_role";

grant REFERENCES on table public."pagos_entrada_qr" to "service_role";

grant TRIGGER on table public."pagos_entrada_qr" to "service_role";

grant INSERT on table public."pagos_entrada_qr_lineas" to "service_role";

grant SELECT on table public."pagos_entrada_qr_lineas" to "service_role";

grant UPDATE on table public."pagos_entrada_qr_lineas" to "service_role";

grant DELETE on table public."pagos_entrada_qr_lineas" to "service_role";

grant TRUNCATE on table public."pagos_entrada_qr_lineas" to "service_role";

grant REFERENCES on table public."pagos_entrada_qr_lineas" to "service_role";

grant TRIGGER on table public."pagos_entrada_qr_lineas" to "service_role";

grant INSERT on table public."productos" to "service_role";

grant SELECT on table public."productos" to "service_role";

grant UPDATE on table public."productos" to "service_role";

grant DELETE on table public."productos" to "service_role";

grant TRUNCATE on table public."productos" to "service_role";

grant REFERENCES on table public."productos" to "service_role";

grant TRIGGER on table public."productos" to "service_role";

grant SELECT on table public."productos" to "authenticated";

grant INSERT on table public."recargas" to "service_role";

grant SELECT on table public."recargas" to "service_role";

grant UPDATE on table public."recargas" to "service_role";

grant DELETE on table public."recargas" to "service_role";

grant TRUNCATE on table public."recargas" to "service_role";

grant REFERENCES on table public."recargas" to "service_role";

grant TRIGGER on table public."recargas" to "service_role";

grant INSERT on table public."registros_acceso" to "service_role";

grant SELECT on table public."registros_acceso" to "service_role";

grant UPDATE on table public."registros_acceso" to "service_role";

grant DELETE on table public."registros_acceso" to "service_role";

grant TRUNCATE on table public."registros_acceso" to "service_role";

grant REFERENCES on table public."registros_acceso" to "service_role";

grant TRIGGER on table public."registros_acceso" to "service_role";

grant INSERT on table public."reportes_acceso" to "service_role";

grant SELECT on table public."reportes_acceso" to "service_role";

grant UPDATE on table public."reportes_acceso" to "service_role";

grant DELETE on table public."reportes_acceso" to "service_role";

grant TRUNCATE on table public."reportes_acceso" to "service_role";

grant REFERENCES on table public."reportes_acceso" to "service_role";

grant TRIGGER on table public."reportes_acceso" to "service_role";

grant INSERT on table public."reportes_recarga" to "service_role";

grant SELECT on table public."reportes_recarga" to "service_role";

grant UPDATE on table public."reportes_recarga" to "service_role";

grant DELETE on table public."reportes_recarga" to "service_role";

grant TRUNCATE on table public."reportes_recarga" to "service_role";

grant REFERENCES on table public."reportes_recarga" to "service_role";

grant TRIGGER on table public."reportes_recarga" to "service_role";

grant INSERT on table public."solicitudes_organizador" to "anon";

grant SELECT on table public."solicitudes_organizador" to "anon";

grant UPDATE on table public."solicitudes_organizador" to "anon";

grant DELETE on table public."solicitudes_organizador" to "anon";

grant TRUNCATE on table public."solicitudes_organizador" to "anon";

grant REFERENCES on table public."solicitudes_organizador" to "anon";

grant TRIGGER on table public."solicitudes_organizador" to "anon";

grant INSERT on table public."solicitudes_organizador" to "authenticated";

grant SELECT on table public."solicitudes_organizador" to "authenticated";

grant UPDATE on table public."solicitudes_organizador" to "authenticated";

grant DELETE on table public."solicitudes_organizador" to "authenticated";

grant TRUNCATE on table public."solicitudes_organizador" to "authenticated";

grant REFERENCES on table public."solicitudes_organizador" to "authenticated";

grant TRIGGER on table public."solicitudes_organizador" to "authenticated";

grant INSERT on table public."solicitudes_organizador" to "service_role";

grant SELECT on table public."solicitudes_organizador" to "service_role";

grant UPDATE on table public."solicitudes_organizador" to "service_role";

grant DELETE on table public."solicitudes_organizador" to "service_role";

grant TRUNCATE on table public."solicitudes_organizador" to "service_role";

grant REFERENCES on table public."solicitudes_organizador" to "service_role";

grant TRIGGER on table public."solicitudes_organizador" to "service_role";

grant INSERT on table public."tipos_ticket" to "anon";

grant SELECT on table public."tipos_ticket" to "anon";

grant UPDATE on table public."tipos_ticket" to "anon";

grant DELETE on table public."tipos_ticket" to "anon";

grant TRUNCATE on table public."tipos_ticket" to "anon";

grant REFERENCES on table public."tipos_ticket" to "anon";

grant TRIGGER on table public."tipos_ticket" to "anon";

grant INSERT on table public."tipos_ticket" to "authenticated";

grant SELECT on table public."tipos_ticket" to "authenticated";

grant UPDATE on table public."tipos_ticket" to "authenticated";

grant DELETE on table public."tipos_ticket" to "authenticated";

grant TRUNCATE on table public."tipos_ticket" to "authenticated";

grant REFERENCES on table public."tipos_ticket" to "authenticated";

grant TRIGGER on table public."tipos_ticket" to "authenticated";

grant INSERT on table public."tipos_ticket" to "service_role";

grant SELECT on table public."tipos_ticket" to "service_role";

grant UPDATE on table public."tipos_ticket" to "service_role";

grant DELETE on table public."tipos_ticket" to "service_role";

grant TRUNCATE on table public."tipos_ticket" to "service_role";

grant REFERENCES on table public."tipos_ticket" to "service_role";

grant TRIGGER on table public."tipos_ticket" to "service_role";

grant INSERT on table public."usuarios" to "anon";

grant SELECT on table public."usuarios" to "anon";

grant UPDATE on table public."usuarios" to "anon";

grant DELETE on table public."usuarios" to "anon";

grant TRUNCATE on table public."usuarios" to "anon";

grant REFERENCES on table public."usuarios" to "anon";

grant TRIGGER on table public."usuarios" to "anon";

grant INSERT on table public."usuarios" to "authenticated";

grant SELECT on table public."usuarios" to "authenticated";

grant UPDATE on table public."usuarios" to "authenticated";

grant DELETE on table public."usuarios" to "authenticated";

grant TRUNCATE on table public."usuarios" to "authenticated";

grant REFERENCES on table public."usuarios" to "authenticated";

grant TRIGGER on table public."usuarios" to "authenticated";

grant INSERT on table public."usuarios" to "service_role";

grant SELECT on table public."usuarios" to "service_role";

grant UPDATE on table public."usuarios" to "service_role";

grant DELETE on table public."usuarios" to "service_role";

grant TRUNCATE on table public."usuarios" to "service_role";

grant REFERENCES on table public."usuarios" to "service_role";

grant TRIGGER on table public."usuarios" to "service_role";

grant INSERT on table public."venta_items" to "service_role";

grant SELECT on table public."venta_items" to "service_role";

grant UPDATE on table public."venta_items" to "service_role";

grant DELETE on table public."venta_items" to "service_role";

grant REFERENCES on table public."venta_items" to "service_role";

grant INSERT on table public."ventas" to "service_role";

grant SELECT on table public."ventas" to "service_role";

grant UPDATE on table public."ventas" to "service_role";

grant DELETE on table public."ventas" to "service_role";

grant REFERENCES on table public."ventas" to "service_role";

grant INSERT on table public."vinculos_qr_fisico" to "service_role";

grant SELECT on table public."vinculos_qr_fisico" to "service_role";

grant UPDATE on table public."vinculos_qr_fisico" to "service_role";

grant DELETE on table public."vinculos_qr_fisico" to "service_role";

grant TRUNCATE on table public."vinculos_qr_fisico" to "service_role";

grant REFERENCES on table public."vinculos_qr_fisico" to "service_role";

grant TRIGGER on table public."vinculos_qr_fisico" to "service_role";

grant SELECT on sequence public."solicitudes_organizador_id_seq" to "anon";

grant UPDATE on sequence public."solicitudes_organizador_id_seq" to "anon";

grant USAGE on sequence public."solicitudes_organizador_id_seq" to "anon";

grant SELECT on sequence public."solicitudes_organizador_id_seq" to "authenticated";

grant UPDATE on sequence public."solicitudes_organizador_id_seq" to "authenticated";

grant USAGE on sequence public."solicitudes_organizador_id_seq" to "authenticated";

grant SELECT on sequence public."solicitudes_organizador_id_seq" to "service_role";

grant UPDATE on sequence public."solicitudes_organizador_id_seq" to "service_role";

grant USAGE on sequence public."solicitudes_organizador_id_seq" to "service_role";

grant SELECT on sequence public."tipos_ticket_id_seq" to "anon";

grant UPDATE on sequence public."tipos_ticket_id_seq" to "anon";

grant USAGE on sequence public."tipos_ticket_id_seq" to "anon";

grant SELECT on sequence public."tipos_ticket_id_seq" to "authenticated";

grant UPDATE on sequence public."tipos_ticket_id_seq" to "authenticated";

grant USAGE on sequence public."tipos_ticket_id_seq" to "authenticated";

grant SELECT on sequence public."tipos_ticket_id_seq" to "service_role";

grant UPDATE on sequence public."tipos_ticket_id_seq" to "service_role";

grant USAGE on sequence public."tipos_ticket_id_seq" to "service_role";

grant SELECT on sequence public."entradas_id_seq" to "anon";

grant UPDATE on sequence public."entradas_id_seq" to "anon";

grant USAGE on sequence public."entradas_id_seq" to "anon";

grant SELECT on sequence public."entradas_id_seq" to "authenticated";

grant UPDATE on sequence public."entradas_id_seq" to "authenticated";

grant USAGE on sequence public."entradas_id_seq" to "authenticated";

grant SELECT on sequence public."entradas_id_seq" to "service_role";

grant UPDATE on sequence public."entradas_id_seq" to "service_role";

grant USAGE on sequence public."entradas_id_seq" to "service_role";

grant SELECT on sequence public."asignaciones_staff_id_seq" to "anon";

grant UPDATE on sequence public."asignaciones_staff_id_seq" to "anon";

grant USAGE on sequence public."asignaciones_staff_id_seq" to "anon";

grant SELECT on sequence public."asignaciones_staff_id_seq" to "authenticated";

grant UPDATE on sequence public."asignaciones_staff_id_seq" to "authenticated";

grant USAGE on sequence public."asignaciones_staff_id_seq" to "authenticated";

grant SELECT on sequence public."asignaciones_staff_id_seq" to "service_role";

grant UPDATE on sequence public."asignaciones_staff_id_seq" to "service_role";

grant USAGE on sequence public."asignaciones_staff_id_seq" to "service_role";

grant SELECT on sequence public."devoluciones_id_seq" to "anon";

grant UPDATE on sequence public."devoluciones_id_seq" to "anon";

grant USAGE on sequence public."devoluciones_id_seq" to "anon";

grant SELECT on sequence public."devoluciones_id_seq" to "authenticated";

grant UPDATE on sequence public."devoluciones_id_seq" to "authenticated";

grant USAGE on sequence public."devoluciones_id_seq" to "authenticated";

grant SELECT on sequence public."devoluciones_id_seq" to "service_role";

grant UPDATE on sequence public."devoluciones_id_seq" to "service_role";

grant USAGE on sequence public."devoluciones_id_seq" to "service_role";

grant SELECT on sequence public."saldos_puntos_id_seq" to "anon";

grant UPDATE on sequence public."saldos_puntos_id_seq" to "anon";

grant USAGE on sequence public."saldos_puntos_id_seq" to "anon";

grant SELECT on sequence public."saldos_puntos_id_seq" to "authenticated";

grant UPDATE on sequence public."saldos_puntos_id_seq" to "authenticated";

grant USAGE on sequence public."saldos_puntos_id_seq" to "authenticated";

grant SELECT on sequence public."saldos_puntos_id_seq" to "service_role";

grant UPDATE on sequence public."saldos_puntos_id_seq" to "service_role";

grant USAGE on sequence public."saldos_puntos_id_seq" to "service_role";

grant SELECT on sequence public."solicitudes_devolucion_id_seq" to "anon";

grant UPDATE on sequence public."solicitudes_devolucion_id_seq" to "anon";

grant USAGE on sequence public."solicitudes_devolucion_id_seq" to "anon";

grant SELECT on sequence public."solicitudes_devolucion_id_seq" to "authenticated";

grant UPDATE on sequence public."solicitudes_devolucion_id_seq" to "authenticated";

grant USAGE on sequence public."solicitudes_devolucion_id_seq" to "authenticated";

grant SELECT on sequence public."solicitudes_devolucion_id_seq" to "service_role";

grant UPDATE on sequence public."solicitudes_devolucion_id_seq" to "service_role";

grant USAGE on sequence public."solicitudes_devolucion_id_seq" to "service_role";

grant SELECT on sequence public."recargas_id_seq" to "anon";

grant UPDATE on sequence public."recargas_id_seq" to "anon";

grant USAGE on sequence public."recargas_id_seq" to "anon";

grant SELECT on sequence public."recargas_id_seq" to "authenticated";

grant UPDATE on sequence public."recargas_id_seq" to "authenticated";

grant USAGE on sequence public."recargas_id_seq" to "authenticated";

grant SELECT on sequence public."recargas_id_seq" to "service_role";

grant UPDATE on sequence public."recargas_id_seq" to "service_role";

grant USAGE on sequence public."recargas_id_seq" to "service_role";

grant SELECT on sequence public."registros_acceso_id_seq" to "anon";

grant UPDATE on sequence public."registros_acceso_id_seq" to "anon";

grant USAGE on sequence public."registros_acceso_id_seq" to "anon";

grant SELECT on sequence public."registros_acceso_id_seq" to "authenticated";

grant UPDATE on sequence public."registros_acceso_id_seq" to "authenticated";

grant USAGE on sequence public."registros_acceso_id_seq" to "authenticated";

grant SELECT on sequence public."registros_acceso_id_seq" to "service_role";

grant UPDATE on sequence public."registros_acceso_id_seq" to "service_role";

grant USAGE on sequence public."registros_acceso_id_seq" to "service_role";

grant SELECT on sequence public."reportes_acceso_id_seq" to "anon";

grant UPDATE on sequence public."reportes_acceso_id_seq" to "anon";

grant USAGE on sequence public."reportes_acceso_id_seq" to "anon";

grant SELECT on sequence public."reportes_acceso_id_seq" to "authenticated";

grant UPDATE on sequence public."reportes_acceso_id_seq" to "authenticated";

grant USAGE on sequence public."reportes_acceso_id_seq" to "authenticated";

grant SELECT on sequence public."reportes_acceso_id_seq" to "service_role";

grant UPDATE on sequence public."reportes_acceso_id_seq" to "service_role";

grant USAGE on sequence public."reportes_acceso_id_seq" to "service_role";

grant SELECT on sequence public."reportes_recarga_id_seq" to "anon";

grant UPDATE on sequence public."reportes_recarga_id_seq" to "anon";

grant USAGE on sequence public."reportes_recarga_id_seq" to "anon";

grant SELECT on sequence public."reportes_recarga_id_seq" to "authenticated";

grant UPDATE on sequence public."reportes_recarga_id_seq" to "authenticated";

grant USAGE on sequence public."reportes_recarga_id_seq" to "authenticated";

grant SELECT on sequence public."reportes_recarga_id_seq" to "service_role";

grant UPDATE on sequence public."reportes_recarga_id_seq" to "service_role";

grant USAGE on sequence public."reportes_recarga_id_seq" to "service_role";

grant SELECT on sequence public."lotes_qr_fisico_id_seq" to "anon";

grant UPDATE on sequence public."lotes_qr_fisico_id_seq" to "anon";

grant USAGE on sequence public."lotes_qr_fisico_id_seq" to "anon";

grant SELECT on sequence public."lotes_qr_fisico_id_seq" to "authenticated";

grant UPDATE on sequence public."lotes_qr_fisico_id_seq" to "authenticated";

grant USAGE on sequence public."lotes_qr_fisico_id_seq" to "authenticated";

grant SELECT on sequence public."lotes_qr_fisico_id_seq" to "service_role";

grant UPDATE on sequence public."lotes_qr_fisico_id_seq" to "service_role";

grant USAGE on sequence public."lotes_qr_fisico_id_seq" to "service_role";

grant SELECT on sequence public."vinculos_qr_fisico_id_seq" to "anon";

grant UPDATE on sequence public."vinculos_qr_fisico_id_seq" to "anon";

grant USAGE on sequence public."vinculos_qr_fisico_id_seq" to "anon";

grant SELECT on sequence public."vinculos_qr_fisico_id_seq" to "authenticated";

grant UPDATE on sequence public."vinculos_qr_fisico_id_seq" to "authenticated";

grant USAGE on sequence public."vinculos_qr_fisico_id_seq" to "authenticated";

grant SELECT on sequence public."vinculos_qr_fisico_id_seq" to "service_role";

grant UPDATE on sequence public."vinculos_qr_fisico_id_seq" to "service_role";

grant USAGE on sequence public."vinculos_qr_fisico_id_seq" to "service_role";

grant SELECT on sequence public."ayudantes_id_seq" to "anon";

grant UPDATE on sequence public."ayudantes_id_seq" to "anon";

grant USAGE on sequence public."ayudantes_id_seq" to "anon";

grant SELECT on sequence public."ayudantes_id_seq" to "authenticated";

grant UPDATE on sequence public."ayudantes_id_seq" to "authenticated";

grant USAGE on sequence public."ayudantes_id_seq" to "authenticated";

grant SELECT on sequence public."ayudantes_id_seq" to "service_role";

grant UPDATE on sequence public."ayudantes_id_seq" to "service_role";

grant USAGE on sequence public."ayudantes_id_seq" to "service_role";

grant SELECT on sequence public."negocios_id_seq" to "anon";

grant UPDATE on sequence public."negocios_id_seq" to "anon";

grant USAGE on sequence public."negocios_id_seq" to "anon";

grant SELECT on sequence public."negocios_id_seq" to "authenticated";

grant UPDATE on sequence public."negocios_id_seq" to "authenticated";

grant USAGE on sequence public."negocios_id_seq" to "authenticated";

grant SELECT on sequence public."negocios_id_seq" to "service_role";

grant UPDATE on sequence public."negocios_id_seq" to "service_role";

grant USAGE on sequence public."negocios_id_seq" to "service_role";

grant SELECT on sequence public."productos_id_seq" to "anon";

grant UPDATE on sequence public."productos_id_seq" to "anon";

grant USAGE on sequence public."productos_id_seq" to "anon";

grant SELECT on sequence public."productos_id_seq" to "authenticated";

grant UPDATE on sequence public."productos_id_seq" to "authenticated";

grant USAGE on sequence public."productos_id_seq" to "authenticated";

grant SELECT on sequence public."productos_id_seq" to "service_role";

grant UPDATE on sequence public."productos_id_seq" to "service_role";

grant USAGE on sequence public."productos_id_seq" to "service_role";

grant SELECT on sequence public."ventas_id_seq" to "anon";

grant UPDATE on sequence public."ventas_id_seq" to "anon";

grant USAGE on sequence public."ventas_id_seq" to "anon";

grant SELECT on sequence public."ventas_id_seq" to "authenticated";

grant UPDATE on sequence public."ventas_id_seq" to "authenticated";

grant USAGE on sequence public."ventas_id_seq" to "authenticated";

grant SELECT on sequence public."ventas_id_seq" to "service_role";

grant UPDATE on sequence public."ventas_id_seq" to "service_role";

grant USAGE on sequence public."ventas_id_seq" to "service_role";

grant SELECT on sequence public."auditoria_accesos_id_seq" to "anon";

grant UPDATE on sequence public."auditoria_accesos_id_seq" to "anon";

grant USAGE on sequence public."auditoria_accesos_id_seq" to "anon";

grant SELECT on sequence public."auditoria_accesos_id_seq" to "authenticated";

grant UPDATE on sequence public."auditoria_accesos_id_seq" to "authenticated";

grant USAGE on sequence public."auditoria_accesos_id_seq" to "authenticated";

grant SELECT on sequence public."auditoria_accesos_id_seq" to "service_role";

grant UPDATE on sequence public."auditoria_accesos_id_seq" to "service_role";

grant USAGE on sequence public."auditoria_accesos_id_seq" to "service_role";

grant SELECT on sequence public."categorias_evento_id_seq" to "anon";

grant UPDATE on sequence public."categorias_evento_id_seq" to "anon";

grant USAGE on sequence public."categorias_evento_id_seq" to "anon";

grant SELECT on sequence public."categorias_evento_id_seq" to "authenticated";

grant UPDATE on sequence public."categorias_evento_id_seq" to "authenticated";

grant USAGE on sequence public."categorias_evento_id_seq" to "authenticated";

grant SELECT on sequence public."categorias_evento_id_seq" to "service_role";

grant UPDATE on sequence public."categorias_evento_id_seq" to "service_role";

grant USAGE on sequence public."categorias_evento_id_seq" to "service_role";

grant SELECT on sequence public."compras_id_seq" to "anon";

grant UPDATE on sequence public."compras_id_seq" to "anon";

grant USAGE on sequence public."compras_id_seq" to "anon";

grant SELECT on sequence public."compras_id_seq" to "authenticated";

grant UPDATE on sequence public."compras_id_seq" to "authenticated";

grant USAGE on sequence public."compras_id_seq" to "authenticated";

grant SELECT on sequence public."compras_id_seq" to "service_role";

grant UPDATE on sequence public."compras_id_seq" to "service_role";

grant USAGE on sequence public."compras_id_seq" to "service_role";

grant SELECT on sequence public."devb_movimientos_id_seq" to "anon";

grant UPDATE on sequence public."devb_movimientos_id_seq" to "anon";

grant USAGE on sequence public."devb_movimientos_id_seq" to "anon";

grant SELECT on sequence public."devb_movimientos_id_seq" to "authenticated";

grant UPDATE on sequence public."devb_movimientos_id_seq" to "authenticated";

grant USAGE on sequence public."devb_movimientos_id_seq" to "authenticated";

grant SELECT on sequence public."devb_movimientos_id_seq" to "service_role";

grant UPDATE on sequence public."devb_movimientos_id_seq" to "service_role";

grant USAGE on sequence public."devb_movimientos_id_seq" to "service_role";

grant SELECT on sequence public."eventos_id_seq" to "anon";

grant UPDATE on sequence public."eventos_id_seq" to "anon";

grant USAGE on sequence public."eventos_id_seq" to "anon";

grant SELECT on sequence public."eventos_id_seq" to "authenticated";

grant UPDATE on sequence public."eventos_id_seq" to "authenticated";

grant USAGE on sequence public."eventos_id_seq" to "authenticated";

grant SELECT on sequence public."eventos_id_seq" to "service_role";

grant UPDATE on sequence public."eventos_id_seq" to "service_role";

grant USAGE on sequence public."eventos_id_seq" to "service_role";

grant SELECT on sequence public."pagos_entrada_qr_lineas_id_seq" to "anon";

grant UPDATE on sequence public."pagos_entrada_qr_lineas_id_seq" to "anon";

grant USAGE on sequence public."pagos_entrada_qr_lineas_id_seq" to "anon";

grant SELECT on sequence public."pagos_entrada_qr_lineas_id_seq" to "authenticated";

grant UPDATE on sequence public."pagos_entrada_qr_lineas_id_seq" to "authenticated";

grant USAGE on sequence public."pagos_entrada_qr_lineas_id_seq" to "authenticated";

grant SELECT on sequence public."pagos_entrada_qr_lineas_id_seq" to "service_role";

grant UPDATE on sequence public."pagos_entrada_qr_lineas_id_seq" to "service_role";

grant USAGE on sequence public."pagos_entrada_qr_lineas_id_seq" to "service_role";

grant SELECT on sequence public."reportes_entrada_id_seq" to "anon";

grant UPDATE on sequence public."reportes_entrada_id_seq" to "anon";

grant USAGE on sequence public."reportes_entrada_id_seq" to "anon";

grant SELECT on sequence public."reportes_entrada_id_seq" to "authenticated";

grant UPDATE on sequence public."reportes_entrada_id_seq" to "authenticated";

grant USAGE on sequence public."reportes_entrada_id_seq" to "authenticated";

grant SELECT on sequence public."reportes_entrada_id_seq" to "service_role";

grant UPDATE on sequence public."reportes_entrada_id_seq" to "service_role";

grant USAGE on sequence public."reportes_entrada_id_seq" to "service_role";

grant SELECT on sequence public."venta_items_id_seq" to "anon";

grant UPDATE on sequence public."venta_items_id_seq" to "anon";

grant USAGE on sequence public."venta_items_id_seq" to "anon";

grant SELECT on sequence public."venta_items_id_seq" to "authenticated";

grant UPDATE on sequence public."venta_items_id_seq" to "authenticated";

grant USAGE on sequence public."venta_items_id_seq" to "authenticated";

grant SELECT on sequence public."venta_items_id_seq" to "service_role";

grant UPDATE on sequence public."venta_items_id_seq" to "service_role";

grant USAGE on sequence public."venta_items_id_seq" to "service_role";

revoke all on function devb_archivo(text,integer,uuid,text) from PUBLIC;

revoke all on function cancelar_solicitud_devolucion(integer) from PUBLIC;

grant execute on function cancelar_solicitud_devolucion(integer) to "authenticated";

revoke all on function devb_inmutable() from PUBLIC;

revoke all on function devb_exigir_staff(integer,text) from PUBLIC;

revoke all on function devb_identidad_bloqueada(text,integer) from PUBLIC;

revoke all on function devb_reintento(uuid,jsonb) from PUBLIC;

revoke all on function devb_tasa(integer) from PUBLIC;

revoke all on function devb_eventos(text) from PUBLIC;

grant execute on function devb_eventos(text) to "authenticated";

revoke all on function consultar_saldo_staff(integer,text,text) from PUBLIC;

grant execute on function consultar_saldo_staff(integer,text,text) to "authenticated";

revoke all on function registrar_recarga(integer,text,numeric,uuid) from PUBLIC;

grant execute on function registrar_recarga(integer,text,numeric,uuid) to "authenticated";

revoke all on function ajustar_recarga(integer,numeric,text,uuid) from PUBLIC;

grant execute on function ajustar_recarga(integer,numeric,text,uuid) to "authenticated";

revoke all on function reportar_recarga(integer,text,uuid) from PUBLIC;

grant execute on function reportar_recarga(integer,text,uuid) to "authenticated";

revoke all on function registrar_devolucion(integer,text,numeric,text,text,uuid) from PUBLIC;

grant execute on function registrar_devolucion(integer,text,numeric,text,text,uuid) to "authenticated";

revoke all on function liquidar_solicitud_devolucion(integer) from PUBLIC;

grant execute on function liquidar_solicitud_devolucion(integer) to "authenticated";

revoke all on function consultar_mis_saldos() from PUBLIC;

grant execute on function consultar_mis_saldos() to "authenticated";

revoke all on function consultar_ticket_extraviado(text,integer) from PUBLIC;

grant execute on function consultar_ticket_extraviado(text,integer) to "authenticated";

revoke all on function historial_recargas(integer,integer) from PUBLIC;

grant execute on function historial_recargas(integer,integer) to "authenticated";

revoke all on function mis_reportes_recarga(integer) from PUBLIC;

grant execute on function mis_reportes_recarga(integer) to "authenticated";

revoke all on function historial_devoluciones(integer,integer) from PUBLIC;

grant execute on function historial_devoluciones(integer,integer) to "authenticated";

revoke all on function handle_new_user() from PUBLIC;

grant execute on function handle_new_user() to PUBLIC;

grant execute on function handle_new_user() to "anon";

grant execute on function handle_new_user() to "authenticated";

grant execute on function handle_new_user() to "service_role";

revoke all on function qpass_cliente_activo() from PUBLIC;

grant execute on function qpass_cliente_activo() to "authenticated";

grant execute on function qpass_cliente_activo() to "service_role";

revoke all on function qpass_qr_reservados(integer,uuid) from PUBLIC;

grant execute on function qpass_qr_reservados(integer,uuid) to "service_role";

revoke all on function qpass_qr_proteger_cupo() from PUBLIC;

grant execute on function qpass_qr_proteger_cupo() to "service_role";

revoke all on function qpass_qr_dto(uuid) from PUBLIC;

grant execute on function qpass_qr_dto(uuid) to "service_role";

revoke all on function comprar_entradas(text,jsonb,text) from PUBLIC;

grant execute on function comprar_entradas(text,jsonb,text) to "service_role";

revoke all on function preparar_pago_entrada_qr(uuid,text,jsonb,text) from PUBLIC;

grant execute on function preparar_pago_entrada_qr(uuid,text,jsonb,text) to "authenticated";

grant execute on function preparar_pago_entrada_qr(uuid,text,jsonb,text) to "service_role";

revoke all on function consultar_pago_entrada_qr(uuid) from PUBLIC;

grant execute on function consultar_pago_entrada_qr(uuid) to "authenticated";

grant execute on function consultar_pago_entrada_qr(uuid) to "service_role";

revoke all on function cancelar_pago_entrada_qr(uuid) from PUBLIC;

grant execute on function cancelar_pago_entrada_qr(uuid) to "authenticated";

grant execute on function cancelar_pago_entrada_qr(uuid) to "service_role";

revoke all on function confirmar_pago_entrada_qr(uuid,uuid,text,text,text) from PUBLIC;

grant execute on function confirmar_pago_entrada_qr(uuid,uuid,text,text,text) to "service_role";

revoke all on function es_admin() from PUBLIC;

grant execute on function es_admin() to "anon";

grant execute on function es_admin() to "authenticated";

grant execute on function es_admin() to "service_role";

revoke all on function evento_tiene_entradas(integer) from PUBLIC;

grant execute on function evento_tiene_entradas(integer) to "authenticated";

grant execute on function evento_tiene_entradas(integer) to "service_role";

revoke all on function proteger_campos_evento() from PUBLIC;

grant execute on function proteger_campos_evento() to PUBLIC;

grant execute on function proteger_campos_evento() to "anon";

grant execute on function proteger_campos_evento() to "authenticated";

grant execute on function proteger_campos_evento() to "service_role";

revoke all on function eliminar_evento_sin_ventas(integer) from PUBLIC;

grant execute on function eliminar_evento_sin_ventas(integer) to "authenticated";

grant execute on function eliminar_evento_sin_ventas(integer) to "service_role";

revoke all on function estadisticas_evento(integer) from PUBLIC;

grant execute on function estadisticas_evento(integer) to "authenticated";

grant execute on function estadisticas_evento(integer) to "service_role";

revoke all on function consultar_propietario_qr_organizador(integer,text) from PUBLIC;

grant execute on function consultar_propietario_qr_organizador(integer,text) to "authenticated";

revoke all on function usuarios_proteger_campos() from PUBLIC;

grant execute on function usuarios_proteger_campos() to PUBLIC;

grant execute on function usuarios_proteger_campos() to "anon";

grant execute on function usuarios_proteger_campos() to "authenticated";

grant execute on function usuarios_proteger_campos() to "service_role";

revoke all on function sincronizar_correo_usuario() from PUBLIC;

grant execute on function sincronizar_correo_usuario() to "service_role";

revoke all on function listar_reportes_admin(text,text,text) from PUBLIC;

grant execute on function listar_reportes_admin(text,text,text) to "authenticated";

grant execute on function listar_reportes_admin(text,text,text) to "service_role";

revoke all on function resolver_reporte_admin(text,integer) from PUBLIC;

grant execute on function resolver_reporte_admin(text,integer) to "authenticated";

grant execute on function resolver_reporte_admin(text,integer) to "service_role";

revoke all on function qpass_autorizado_evento(integer,text[]) from PUBLIC;

grant execute on function qpass_autorizado_evento(integer,text[]) to "authenticated";

grant execute on function qpass_autorizado_evento(integer,text[]) to "service_role";

revoke all on function generar_lote_qr(integer,integer,uuid) from PUBLIC;

grant execute on function generar_lote_qr(integer,integer,uuid) to "authenticated";

grant execute on function generar_lote_qr(integer,integer,uuid) to "service_role";

revoke all on function consultar_lote_qr(integer) from PUBLIC;

grant execute on function consultar_lote_qr(integer) to "authenticated";

grant execute on function consultar_lote_qr(integer) to "service_role";

revoke all on function consultar_saldo_venta(integer,integer,text) from PUBLIC;

grant execute on function consultar_saldo_venta(integer,integer,text) to "authenticated";

revoke all on function cobrar_venta(integer,integer,text,jsonb,uuid,numeric) from PUBLIC;

grant execute on function cobrar_venta(integer,integer,text,jsonb,uuid,numeric) to "authenticated";

revoke all on function consultar_resumen_ventas(integer) from PUBLIC;

grant execute on function consultar_resumen_ventas(integer) to "authenticated";

revoke all on function consultar_historial_ventas(integer,date,date,integer,text,integer,integer) from PUBLIC;

grant execute on function consultar_historial_ventas(integer,date,date,integer,text,integer,integer) to "authenticated";

revoke all on function vincular_manilla(text,text,text) from PUBLIC;

grant execute on function vincular_manilla(text,text,text) to "authenticated";

grant execute on function vincular_manilla(text,text,text) to "service_role";

revoke all on function identificar_qr(text,integer) from PUBLIC;

grant execute on function identificar_qr(text,integer) to "authenticated";

grant execute on function identificar_qr(text,integer) to "service_role";

revoke all on function devc_dueno_activo() from PUBLIC;

grant execute on function devc_dueno_activo() to "authenticated";

grant execute on function devc_dueno_activo() to "service_role";

revoke all on function devc_es_dueno(integer) from PUBLIC;

grant execute on function devc_es_dueno(integer) to "authenticated";

grant execute on function devc_es_dueno(integer) to "service_role";

revoke all on function resumen_dashboard(integer) from PUBLIC;

grant execute on function resumen_dashboard(integer) to "authenticated";

grant execute on function resumen_dashboard(integer) to "service_role";

revoke all on function comprar_entradas_prueba(text,jsonb,text,uuid,text) from PUBLIC;

grant execute on function comprar_entradas_prueba(text,jsonb,text,uuid,text) to "service_role";

revoke all on function eventos_supervisor() from PUBLIC;

grant execute on function eventos_supervisor() to "authenticated";

grant execute on function eventos_supervisor() to "service_role";

revoke all on function registrar_acceso(text,integer,boolean,text,uuid) from PUBLIC;

grant execute on function registrar_acceso(text,integer,boolean,text,uuid) to "authenticated";

grant execute on function registrar_acceso(text,integer,boolean,text,uuid) to "service_role";

revoke all on function historial_accesos(integer,text,date,boolean) from PUBLIC;

grant execute on function historial_accesos(integer,text,date,boolean) to "authenticated";

grant execute on function historial_accesos(integer,text,date,boolean) to "service_role";

revoke all on function corregir_acceso(integer,integer,text,text,text,boolean) from PUBLIC;

grant execute on function corregir_acceso(integer,integer,text,text,text,boolean) to "authenticated";

grant execute on function corregir_acceso(integer,integer,text,text,text,boolean) to "service_role";

revoke all on function reportar_acceso(integer,text,uuid) from PUBLIC;

grant execute on function reportar_acceso(integer,text,uuid) to "authenticated";

grant execute on function reportar_acceso(integer,text,uuid) to "service_role";

revoke all on function incrementar_version_edicion() from PUBLIC;

grant execute on function incrementar_version_edicion() to PUBLIC;

grant execute on function incrementar_version_edicion() to "anon";

grant execute on function incrementar_version_edicion() to "authenticated";

grant execute on function incrementar_version_edicion() to "service_role";

revoke all on function devd_negocio_autorizado(integer,integer) from PUBLIC;

grant execute on function devd_negocio_autorizado(integer,integer) to "authenticated";

revoke all on function guardar_evento_completo(integer,uuid,estado_evento,jsonb,jsonb) from PUBLIC;

grant execute on function guardar_evento_completo(integer,uuid,estado_evento,jsonb,jsonb) to "authenticated";

grant execute on function guardar_evento_completo(integer,uuid,estado_evento,jsonb,jsonb) to "service_role";

revoke all on function comprar_entradas_terceros_prueba(text,jsonb,text,uuid,text) from PUBLIC;

grant execute on function comprar_entradas_terceros_prueba(text,jsonb,text,uuid,text) to "service_role";

revoke all on function editar_negocio(integer,text,text,boolean) from PUBLIC;

grant execute on function editar_negocio(integer,text,text,boolean) to "authenticated";

grant execute on function editar_negocio(integer,text,text,boolean) to "service_role";

revoke all on function consultar_compra_propia(text) from PUBLIC;

grant execute on function consultar_compra_propia(text) to "authenticated";

grant execute on function consultar_compra_propia(text) to "service_role";

revoke all on function reportar_entrada_propia(integer,text,uuid) from PUBLIC;

grant execute on function reportar_entrada_propia(integer,text,uuid) to "authenticated";

grant execute on function reportar_entrada_propia(integer,text,uuid) to "service_role";

revoke all on function consultar_catalogo_ayudante(integer) from PUBLIC;

grant execute on function consultar_catalogo_ayudante(integer) to "authenticated";

revoke all on function consultar_detalle_venta(integer,integer) from PUBLIC;

grant execute on function consultar_detalle_venta(integer,integer) to "authenticated";

revoke all on function consultar_mis_reportes_entrada() from PUBLIC;

grant execute on function consultar_mis_reportes_entrada() to "authenticated";

grant execute on function consultar_mis_reportes_entrada() to "service_role";

revoke all on function devd_mantener_reserva() from PUBLIC;

revoke all on function devd_impedir_borrado_financiero() from PUBLIC;

revoke all on function devd_proteger_saldo() from PUBLIC;

revoke all on function devd_venta_visible(integer,integer) from PUBLIC;

revoke all on function devd_venta_dto(integer) from PUBLIC;

revoke all on function devd_validar_venta_confirmada(ventas) from PUBLIC;

revoke all on function devd_proteger_venta_confirmada() from PUBLIC;

revoke all on function devd_comprobar_venta_al_cierre() from PUBLIC;

revoke all on function crear_negocio(text,text) from PUBLIC;

grant execute on function crear_negocio(text,text) to "authenticated";

grant execute on function crear_negocio(text,text) to "service_role";

revoke all on function eliminar_negocio(integer) from PUBLIC;

grant execute on function eliminar_negocio(integer) to "authenticated";

grant execute on function eliminar_negocio(integer) to "service_role";

revoke all on function crear_producto(integer,text,text,numeric,boolean) from PUBLIC;

grant execute on function crear_producto(integer,text,text,numeric,boolean) to "authenticated";

grant execute on function crear_producto(integer,text,text,numeric,boolean) to "service_role";

revoke all on function editar_producto(integer,text,text,numeric,boolean) from PUBLIC;

grant execute on function editar_producto(integer,text,text,numeric,boolean) to "authenticated";

grant execute on function editar_producto(integer,text,text,numeric,boolean) to "service_role";

revoke all on function eliminar_producto(integer) from PUBLIC;

grant execute on function eliminar_producto(integer) to "authenticated";

grant execute on function eliminar_producto(integer) to "service_role";

revoke all on function vincular_ayudante(uuid,integer[]) from PUBLIC;

grant execute on function vincular_ayudante(uuid,integer[]) to "authenticated";

revoke all on function editar_ayudante(uuid,text,integer[],boolean) from PUBLIC;

grant execute on function editar_ayudante(uuid,text,integer[],boolean) to "authenticated";

grant execute on function editar_ayudante(uuid,text,integer[],boolean) to "service_role";

revoke all on function eliminar_ayudante(uuid) from PUBLIC;

grant execute on function eliminar_ayudante(uuid) to "authenticated";

grant execute on function eliminar_ayudante(uuid) to "service_role";

revoke all on function listar_ayudantes_dueno() from PUBLIC;

grant execute on function listar_ayudantes_dueno() to "authenticated";

grant execute on function listar_ayudantes_dueno() to "service_role";

revoke all on function crear_solicitud_devolucion(integer,numeric,text) from PUBLIC;

grant execute on function crear_solicitud_devolucion(integer,numeric,text) to "authenticated";

grant execute on function crear_solicitud_devolucion(integer,numeric,text) to "service_role";

revoke all on function devc_eventos_devolucion_cliente() from PUBLIC;

grant execute on function devc_eventos_devolucion_cliente() to "authenticated";

grant execute on function devc_eventos_devolucion_cliente() to "service_role";

revoke all on function devc_eventos_encargado() from PUBLIC;

grant execute on function devc_eventos_encargado() to "authenticated";

grant execute on function devc_eventos_encargado() to "service_role";

revoke all on function listar_solicitudes_devolucion(integer,text) from PUBLIC;

grant execute on function listar_solicitudes_devolucion(integer,text) to "authenticated";

grant execute on function listar_solicitudes_devolucion(integer,text) to "service_role";

revoke all on function rechazar_solicitud_devolucion(integer) from PUBLIC;

grant execute on function rechazar_solicitud_devolucion(integer) to "authenticated";

grant execute on function rechazar_solicitud_devolucion(integer) to "service_role";

revoke all on function devc_mis_solicitudes_devolucion() from PUBLIC;

grant execute on function devc_mis_solicitudes_devolucion() to "authenticated";

grant execute on function devc_mis_solicitudes_devolucion() to "service_role";

revoke all on function resumen_ventas_dueno() from PUBLIC;

grant execute on function resumen_ventas_dueno() to "authenticated";

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('eventos','eventos',true,5242880,array['image/jpeg','image/png','image/webp']::text[]) on conflict(id) do nothing;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('accesos','accesos',false,5242880,array['image/jpeg','image/png','image/webp']::text[]) on conflict(id) do nothing;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('devoluciones','devoluciones',false,5242880,array['image/png','image/jpeg','image/webp']::text[]) on conflict(id) do nothing;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('devb-evidencias','devb-evidencias',false,2097152,array['image/png','image/jpeg','image/webp']::text[]) on conflict(id) do nothing;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('comprobantes-pago','comprobantes-pago',false,5242880,array['image/jpeg','image/png','image/webp','application/pdf']::text[]) on conflict(id) do nothing;

create index if not exists idx_eventos_estado_fin on public.eventos(estado,fecha_fin);

set local check_function_bodies=on;

-- La asignacion de un ayudante habilita sus negocios en su evento de trabajo.
-- Conservar los vinculos previos: otros ayudantes o ventas pueden necesitarlos.

set local lock_timeout='5s';

create or replace function public.qpass_sincronizar_negocios_ayudante(p_usuario uuid)
returns void language sql security definer set search_path='' as $$
  insert into public.negocios_eventos(negocio_id,evento_id,activo)
  select distinct a.negocio_id,s.evento_id,true
  from public.ayudantes a
  join public.usuarios u on u.id=a.usuario_id and u.rol='ayudante'
  join public.asignaciones_staff s on s.usuario_id=a.usuario_id and s.rol_staff='ayudante'
  where a.usuario_id=p_usuario and a.activo
  on conflict(negocio_id,evento_id) do update set activo=true
  where negocios_eventos.activo is distinct from true;
$$;
revoke all on function public.qpass_sincronizar_negocios_ayudante(uuid) from public,anon,authenticated,service_role;

create or replace function public.qpass_al_asignar_negocio_ayudante()
returns trigger language plpgsql security definer set search_path='' as $$
begin
  perform public.qpass_sincronizar_negocios_ayudante(new.usuario_id);
  return new;
end $$;
revoke all on function public.qpass_al_asignar_negocio_ayudante() from public,anon,authenticated,service_role;

drop trigger if exists qpass_sincronizar_negocios on public.ayudantes;
create trigger qpass_sincronizar_negocios
after insert or update of negocio_id,usuario_id,activo on public.ayudantes
for each row execute function public.qpass_al_asignar_negocio_ayudante();

drop trigger if exists qpass_sincronizar_negocios on public.asignaciones_staff;
create trigger qpass_sincronizar_negocios
after insert or update of usuario_id,evento_id,rol_staff on public.asignaciones_staff
for each row execute function public.qpass_al_asignar_negocio_ayudante();

-- Reparar tambien las asignaciones activas que ya existian.
insert into public.negocios_eventos(negocio_id,evento_id,activo)
select distinct a.negocio_id,s.evento_id,true
from public.ayudantes a
join public.usuarios u on u.id=a.usuario_id and u.rol='ayudante'
join public.asignaciones_staff s on s.usuario_id=a.usuario_id and s.rol_staff='ayudante'
where a.activo
on conflict(negocio_id,evento_id) do update set activo=true
where negocios_eventos.activo is distinct from true;


create or replace function public.qpass_conversion_nuevo_evento()
returns trigger language plpgsql security definer set search_path='' as $$
begin
  insert into public.devb_conversion(evento_id,bs_por_punto,acuerdo)
  values(new.id,1,'Equivalencia estandar de QPass: 1 Bs por punto.')
  on conflict(evento_id) do nothing;
  return new;
end $$;
revoke all on function public.qpass_conversion_nuevo_evento() from public,anon,authenticated,service_role;

drop trigger if exists qpass_conversion_nuevo_evento on public.eventos;
create trigger qpass_conversion_nuevo_evento after insert on public.eventos
for each row execute function public.qpass_conversion_nuevo_evento();

insert into public.devb_conversion(evento_id,bs_por_punto,acuerdo)
select id,1,'Equivalencia estandar de QPass: 1 Bs por punto.' from public.eventos
on conflict(evento_id) do nothing;

commit;
