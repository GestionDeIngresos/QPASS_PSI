-- Ejecutar después de las migraciones A/B/C/D. Transacción idempotente.
-- El banco NO se consulta: el servidor valida el contenido del comprobante.
begin;

alter table public.compras add column if not exists metodo_pago text not null default 'simulado';

create table if not exists public.pagos_entrada_qr (
  id uuid primary key,
  comprador_id uuid not null references public.usuarios(id),
  destino_id uuid not null references public.usuarios(id),
  evento_id integer references public.eventos(id) on delete set null,
  seleccion jsonb not null,
  subtotal numeric(10,2) not null check(subtotal>=0),
  cargos numeric(10,2) not null check(cargos>=0),
  total numeric(10,2) not null check(total>=0),
  estado text not null default 'pendiente' check(estado in ('pendiente','confirmando','confirmado','cancelado')),
  creado_en timestamptz not null default now(),
  vence_en timestamptz not null,
  compra_id integer unique references public.compras(id),
  comprobante_ruta text,
  comprobante_sha256 text,
  referencia text
);
create unique index if not exists pagos_qr_hash_unico on public.pagos_entrada_qr(comprobante_sha256) where estado='confirmado';
create unique index if not exists pagos_qr_referencia_unica on public.pagos_entrada_qr(referencia) where estado='confirmado' and referencia is not null;
create index if not exists pagos_qr_pendientes on public.pagos_entrada_qr(estado,vence_en);
create table if not exists public.pagos_entrada_qr_lineas (
  id bigint generated always as identity primary key,
  pago_id uuid not null references public.pagos_entrada_qr(id) on delete cascade,
  ticket_id integer references public.tipos_ticket(id) on delete set null,
  ticket_ref integer not null,
  nombre text not null,
  precio numeric(10,2) not null check(precio>=0),
  cantidad integer not null check(cantidad between 1 and 10),
  limite integer,
  unique(pago_id,ticket_ref)
);
create index if not exists pagos_qr_lineas_ticket on public.pagos_entrada_qr_lineas(ticket_id,pago_id);
alter table public.pagos_entrada_qr enable row level security;
alter table public.pagos_entrada_qr_lineas enable row level security;
revoke all on public.pagos_entrada_qr, public.pagos_entrada_qr_lineas from public,anon,authenticated;
grant all on public.pagos_entrada_qr,public.pagos_entrada_qr_lineas to service_role;

create or replace function public.qpass_cliente_activo() returns boolean
language sql stable security definer set search_path='' as $$
  select exists(select 1 from public.usuarios where id=auth.uid() and activo and rol='cliente');
$$;
revoke all on function public.qpass_cliente_activo() from public,anon;
grant execute on function public.qpass_cliente_activo() to authenticated;

-- Las políticas previas siguen delimitando la propiedad; estas añaden el rol.
drop policy if exists compras_solo_cliente on public.compras;
create policy compras_solo_cliente on public.compras as restrictive for select to authenticated using(public.qpass_cliente_activo());
drop policy if exists entradas_solo_cliente on public.entradas;
create policy entradas_solo_cliente on public.entradas as restrictive for select to authenticated using(public.qpass_cliente_activo());
drop policy if exists compras_insert_propias on public.compras;
revoke insert,update,delete on public.compras, public.entradas from authenticated,anon;

-- Ningún navegador puede aprobar un pago eligiendo el antiguo resultado de prueba.
do $$ declare f record; begin
  for f in select oid::regprocedure as firma from pg_proc where pronamespace='public'::regnamespace
    and proname in ('comprar_entradas','comprar_entradas_prueba','comprar_entradas_terceros_prueba')
  loop execute format('revoke all on function %s from public,anon,authenticated',f.firma); end loop;
end $$;

create or replace function public.qpass_qr_reservados(p_ticket integer,p_excluir uuid default null) returns integer
language sql stable security definer set search_path='' as $$
  select coalesce(sum(l.cantidad),0)::integer from public.pagos_entrada_qr_lineas l
  join public.pagos_entrada_qr p on p.id=l.pago_id
  where l.ticket_id=p_ticket and p.estado='pendiente' and p.vence_en>now()
    and (p_excluir is null or p.id<>p_excluir);
$$;
revoke all on function public.qpass_qr_reservados(integer,uuid) from public,anon,authenticated;

create or replace function public.qpass_qr_proteger_cupo() returns trigger
language plpgsql security definer set search_path='' as $$
declare n integer;
begin
  n:=public.qpass_qr_reservados(old.id);
  if (tg_op='DELETE' and n>0) or (tg_op='UPDATE' and new.cantidad_disponible<n) then
    raise exception 'CUPO_RESERVADO' using hint='Hay clientes pagando. Espera a que terminen o venza su reserva.';
  end if;
  if tg_op='DELETE' then return old; end if;
  return new;
end $$;
revoke all on function public.qpass_qr_proteger_cupo() from public,anon,authenticated;
drop trigger if exists qpass_qr_proteger_cupo on public.tipos_ticket;
create trigger qpass_qr_proteger_cupo before update of cantidad_disponible or delete on public.tipos_ticket
for each row execute function public.qpass_qr_proteger_cupo();

-- DTO privado, sin QR de entradas ni datos personales del destinatario.
create or replace function public.qpass_qr_dto(p_id uuid) returns jsonb
language sql stable security definer set search_path='' as $$
 select jsonb_build_object('id',p.id,'estado',case when p.estado='pendiente' and p.vence_en<=now() then 'vencido' else p.estado end,
 'subtotal',p.subtotal,'cargos',p.cargos,'total',p.total,'venceEn',p.vence_en,'compraId',p.compra_id::text,
 'lineas',(select jsonb_agg(jsonb_build_object('nombre',l.nombre,'cantidad',l.cantidad,'precio',l.precio) order by l.ticket_ref)
   from public.pagos_entrada_qr_lineas l where l.pago_id=p.id))
 from public.pagos_entrada_qr p where p.id=p_id;
$$;
revoke all on function public.qpass_qr_dto(uuid) from public,anon,authenticated;

create or replace function public.preparar_pago_entrada_qr(p_solicitud uuid,p_evento text,p_lineas jsonb,p_correo text default null)
returns jsonb language plpgsql security definer set search_path='' as $$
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
 select * into ev from public.eventos where id::text=p_evento and estado='publicado' and fecha_evento>now() for share;
 if not found then raise exception 'EVENTO_NO_DISPONIBLE'; end if;
 inicio:=least(now()+interval '30 minutes',ev.fecha_evento);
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
   inicio:=least(inicio,'2026-11-25 00:00:00-04'::timestamptz);
   if inicio<=now() then raise exception 'QR_VENCIDO'; end if;
 end if;
 insert into public.pagos_entrada_qr(id,comprador_id,destino_id,evento_id,seleccion,subtotal,cargos,total,vence_en)
 values(p_solicitud,uid,destino,ev.id,seleccion,subtotal,cargos,subtotal+cargos,inicio);
 insert into public.pagos_entrada_qr_lineas(pago_id,ticket_id,ticket_ref,nombre,precio,cantidad,limite)
 select p_solicitud,tt.id,tt.id,tt.nombre,tt.precio,(l->>'cantidad')::integer,tt.limite_por_usuario from jsonb_array_elements(p_lineas) l
 join public.tipos_ticket tt on tt.id=(l->>'tipo_ticket_id')::integer;
 return public.qpass_qr_dto(p_solicitud);
end $$;
revoke all on function public.preparar_pago_entrada_qr(uuid,text,jsonb,text) from public,anon;
grant execute on function public.preparar_pago_entrada_qr(uuid,text,jsonb,text) to authenticated;

create or replace function public.consultar_pago_entrada_qr(p_pago uuid) returns jsonb
language plpgsql stable security definer set search_path='' as $$
begin
 if not public.qpass_cliente_activo() or not exists(select 1 from public.pagos_entrada_qr where id=p_pago and comprador_id=auth.uid()) then return null; end if;
 return public.qpass_qr_dto(p_pago);
end $$;
revoke all on function public.consultar_pago_entrada_qr(uuid) from public,anon;
grant execute on function public.consultar_pago_entrada_qr(uuid) to authenticated;

create or replace function public.cancelar_pago_entrada_qr(p_pago uuid) returns boolean
language plpgsql security definer set search_path='' as $$
begin
 if not public.qpass_cliente_activo() then raise exception 'SOLO_CLIENTE'; end if;
 update public.pagos_entrada_qr set estado='cancelado' where id=p_pago and comprador_id=auth.uid() and estado='pendiente';
 return found;
end $$;
revoke all on function public.cancelar_pago_entrada_qr(uuid) from public,anon;
grant execute on function public.cancelar_pago_entrada_qr(uuid) to authenticated;

-- SOLO el servidor con secret key, tras leer el archivo y comprobar sus datos.
create or replace function public.confirmar_pago_entrada_qr(p_pago uuid,p_comprador uuid,p_sha256 text,p_ruta text,p_referencia text)
returns jsonb language plpgsql security definer set search_path='' as $$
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
 perform 1 from public.eventos where id=p.evento_id and estado='publicado' and fecha_evento>now() for share;
 if not found then raise exception 'EVENTO_NO_DISPONIBLE'; end if;
 if p.total>0 then
   if p_sha256 is null or p_sha256!~'^[0-9a-f]{64}$' or p_ruta is null
    or p_ruta!~('^'||p_comprador::text||'/'||p_pago::text||'/'||p_sha256||'\.(png|jpg|webp|pdf)$')
    or not exists(select 1 from storage.objects where bucket_id='comprobantes-pago' and name=p_ruta)
     then raise exception 'COMPROBANTE_NO_VALIDO'; end if;
   if exists(select 1 from public.pagos_entrada_qr where estado='confirmado' and (comprobante_sha256=p_sha256 or (p_referencia is not null and referencia=p_referencia))) then raise exception 'COMPROBANTE_REUTILIZADO'; end if;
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
end $$;
revoke all on function public.confirmar_pago_entrada_qr(uuid,uuid,text,text,text) from public,anon,authenticated;
grant execute on function public.confirmar_pago_entrada_qr(uuid,uuid,text,text,text) to service_role;

create or replace function public.consultar_compra_propia(p_compra_id text)
returns jsonb language plpgsql stable security definer set search_path='' as $$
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
   'evento',jsonb_build_object('id',e.id::text,'titulo',e.titulo,'foto_url',e.foto_url,'ubicacion',e.ubicacion,'fecha_evento',e.fecha_evento,'tipo_acceso',e.tipo_acceso)) order by en.id)
 from public.entradas en join public.tipos_ticket t on t.id=en.tipo_ticket_id join public.eventos e on e.id=t.evento_id
 left join public.pagos_entrada_qr p on p.compra_id=c.id left join public.pagos_entrada_qr_lineas pl on pl.pago_id=p.id and pl.ticket_ref=t.id
 where en.compra_id=c.id),'[]'::jsonb));
end $$;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
 values('comprobantes-pago','comprobantes-pago',false,5242880,array['image/jpeg','image/png','image/webp','application/pdf'])
 on conflict(id) do update set public=false,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;
-- La carga la realiza el servidor después de validar el documento. El cliente solo lee lo suyo.
drop policy if exists comprobantes_pago_lectura on storage.objects;
create policy comprobantes_pago_lectura on storage.objects for select to authenticated
using(bucket_id='comprobantes-pago' and public.qpass_cliente_activo() and (storage.foldername(name))[1]=auth.uid()::text);

notify pgrst,'reload schema';
commit;
