-- La asignacion de un ayudante habilita sus negocios en su evento de trabajo.
-- Conservar los vinculos previos: otros ayudantes o ventas pueden necesitarlos.
begin;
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
commit;
