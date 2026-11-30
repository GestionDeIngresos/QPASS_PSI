-- QR BCP vigente hasta el 30/12/2026 inclusive (hora de Bolivia).
-- Mantener este limite sincronizado con CUENTA_QR.vence en lib/pagos/config.ts.
begin;
do $$
declare
  definicion text := pg_get_functiondef('public.preparar_pago_entrada_qr(uuid,text,jsonb,text)'::regprocedure);
begin
  if position('2026-11-25 00:00:00-04' in definicion) > 0 then
    execute replace(definicion, '2026-11-25 00:00:00-04', '2026-12-31 00:00:00-04');
  elsif position('2026-12-31 00:00:00-04' in definicion) = 0 then
    raise exception 'Vencimiento QR inesperado: revisar la funcion antes de renovar.';
  end if;
end $$;
commit;
