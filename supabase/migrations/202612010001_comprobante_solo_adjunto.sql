-- En este entorno el comprobante es un adjunto, no una verificacion bancaria.
-- Se conserva el hash para integridad del archivo, sin exigir que sea unico entre compras.
begin;
do $$
declare
  definicion text := pg_get_functiondef('public.confirmar_pago_entrada_qr(uuid,uuid,text,text,text)'::regprocedure);
  comprobacion text := 'if exists(select 1 from public.pagos_entrada_qr where estado=''confirmado'' and (comprobante_sha256=p_sha256 or (p_referencia is not null and referencia=p_referencia))) then raise exception ''COMPROBANTE_REUTILIZADO''; end if;';
begin
  if position(comprobacion in definicion) > 0 then
    execute replace(definicion, comprobacion, '-- El adjunto no se interpreta como prueba bancaria unica.');
  elsif position('-- El adjunto no se interpreta como prueba bancaria unica.' in definicion) = 0 then
    raise exception 'Funcion de pago inesperada: revisar antes de cambiar la validacion.';
  end if;
end $$;
drop index if exists public.pagos_qr_hash_unico;
commit;
