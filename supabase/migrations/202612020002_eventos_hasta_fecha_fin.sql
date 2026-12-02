-- Un evento publicado permanece disponible hasta su cierre, no hasta su inicio.
begin;
set local lock_timeout='5s';
do $$
declare f record; definicion text;
begin
  for f in select oid from pg_proc where pronamespace='public'::regnamespace
    and proname in ('comprar_entradas','comprar_entradas_terceros_prueba',
      'preparar_pago_entrada_qr','confirmar_pago_entrada_qr','resumen_dashboard',
      'consultar_compra_propia')
  loop
    definicion := pg_get_functiondef(f.oid);
    definicion := replace(definicion, 'e.fecha_evento > now()', '(e.fecha_fin is null or e.fecha_fin > now())');
    definicion := replace(definicion, 'fecha_evento>now()', '(fecha_fin is null or fecha_fin>now())');
    definicion := replace(definicion, 'fecha_evento>=now()', '(fecha_fin is null or fecha_fin>now())');
    definicion := replace(definicion, 'inicio:=least(now()+interval ''30 minutes'',ev.fecha_evento);',
      'inicio:=least(now()+interval ''30 minutes'',coalesce(ev.fecha_fin,''infinity''::timestamptz));');
    definicion := replace(definicion, '''fecha_evento'',e.fecha_evento,''tipo_acceso''',
      '''fecha_evento'',e.fecha_evento,''fecha_fin'',e.fecha_fin,''tipo_acceso''');
    execute definicion;
  end loop;
end $$;
create index if not exists idx_eventos_estado_fin on public.eventos(estado,fecha_fin);
commit;
