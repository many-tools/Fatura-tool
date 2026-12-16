-- Many Tools: accounts klaarzetten vanuit Beheer.
-- Eén keer uitvoeren in Supabase: SQL Editor → New query → plakken → Run.
-- Veilig om opnieuw uit te voeren. (Staat ook in schema.sql.)

-- Beheerder: instellingen en klanten van een account klaarzetten (vóór de eerste login)
create or replace function public.admin_get_records(p_garage uuid, p_kinds text[])
returns table (kind text, id text, data jsonb)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  return query select r.kind, r.id, r.data from public.records r
    where r.garage_id = p_garage and r.kind = any(p_kinds) and not r.deleted;
end $$;

create or replace function public.admin_put_record(p_garage uuid, p_kind text, p_id text, p_data jsonb)
returns text
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  if p_kind not in ('settings', 'customer') then raise exception 'kind not allowed'; end if;
  insert into public.records (garage_id, kind, id, data, deleted)
    values (p_garage, p_kind, p_id, p_data, false)
  on conflict (garage_id, kind, id) do update set data = excluded.data, deleted = false;
  return 'ok';
end $$;

revoke execute on function public.admin_get_records(uuid, text[]), public.admin_put_record(uuid, text, text, jsonb) from public, anon;
grant execute on function public.admin_get_records(uuid, text[]), public.admin_put_record(uuid, text, text, jsonb) to authenticated;
