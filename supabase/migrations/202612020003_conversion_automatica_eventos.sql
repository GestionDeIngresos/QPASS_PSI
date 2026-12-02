-- Equivalencia vigente: 1 Bs por punto. Las tasas existentes se conservan.
begin;
set local lock_timeout='5s';

alter table public.devb_conversion drop constraint devb_conversion_evento_id_fkey;
alter table public.devb_conversion add constraint devb_conversion_evento_id_fkey
foreign key(evento_id) references public.eventos(id) on delete cascade;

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
