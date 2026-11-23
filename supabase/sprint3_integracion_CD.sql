-- QPass · Sprint 3 · Integración C/D
-- Aplicar al final, después de las migraciones D 000..004 y las tres de C.
-- Repetible. No modifica saldo ni ventas existentes.
begin;
set local lock_timeout = '3s';
set local statement_timeout = '30s';

-- Solo el servidor que crea la cuenta puede autorizar su primera vinculación.
-- Evita que otro dueño reclame una cuenta ayudante sin asignación por su UUID.
create table if not exists public.ayudantes_altas_autorizadas (
  usuario_id uuid primary key references public.usuarios(id) on delete cascade,
  dueno_id uuid not null references public.usuarios(id) on delete cascade
);
alter table public.ayudantes_altas_autorizadas enable row level security;
revoke all on public.ayudantes_altas_autorizadas from public, anon, authenticated, service_role;
grant insert on public.ayudantes_altas_autorizadas to service_role;

create or replace function public.vincular_ayudante(
  p_usuario  uuid,
  p_negocios integer[]
) returns void language plpgsql security definer set search_path = '' as $$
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
$$;

revoke all on function public.vincular_ayudante(uuid, integer[]) from public, anon, authenticated, service_role;
grant execute on function public.vincular_ayudante(uuid, integer[]) to authenticated;

create or replace function public.resumen_ventas_dueno()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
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
$$;
revoke all on function public.resumen_ventas_dueno() from public, anon, authenticated, service_role;
grant execute on function public.resumen_ventas_dueno() to authenticated;
commit;
