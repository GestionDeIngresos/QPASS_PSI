-- QPass · Organizador: identificación informativa de asistentes de eventos propios.
-- Ejecutar después de las migraciones A/B/C/D. No modifica entradas ni accesos.
begin;
create or replace function public.consultar_propietario_qr_organizador(p_evento integer,p_codigo text)
returns jsonb language plpgsql stable security definer set search_path='' as $$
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
end $$;
revoke all on function public.consultar_propietario_qr_organizador(integer,text) from public,anon,service_role;
grant execute on function public.consultar_propietario_qr_organizador(integer,text) to authenticated;
notify pgrst,'reload schema';
commit;
