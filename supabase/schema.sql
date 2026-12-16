-- =====================================================================
--  ManyTools Fatura – database voor accounts en cloud
--  Eén keer uitvoeren in Supabase: SQL Editor → New query → plakken → Run.
--  Het script kan veilig opnieuw worden uitgevoerd.
-- =====================================================================

-- ---------- Tabellen ----------
create table if not exists public.garages (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  plan        text not null default 'basis',
  active      boolean not null default true,
  note        text,
  created_at  timestamptz not null default now()
);

-- Uitbreidingen (veilig bij opnieuw uitvoeren)
alter table public.garages add column if not exists sector text not null default 'garage';
alter table public.garages drop constraint if exists garages_plan_check;
alter table public.garages add constraint garages_plan_check check (plan in ('basis','pro','gratis'));
alter table public.garages drop constraint if exists garages_sector_check;
alter table public.garages add constraint garages_sector_check check (sector in ('garage','bouw'));

create table if not exists public.members (
  user_id     uuid primary key references auth.users(id) on delete cascade,
  garage_id   uuid not null references public.garages(id) on delete cascade,
  role        text not null default 'owner' check (role in ('owner','staff')),
  email       text,
  created_at  timestamptz not null default now()
);
create index if not exists members_garage_idx on public.members(garage_id);

create table if not exists public.admins (
  user_id     uuid primary key references auth.users(id) on delete cascade
);

-- Alle gegevens van een garage: instellingen, klanten, facturen, inkoop, voertuigen.
-- Eén rij per item; verwijderen = deleted = true (zo synchroniseren andere apparaten mee).
create table if not exists public.records (
  garage_id   uuid not null references public.garages(id) on delete cascade,
  kind        text not null,
  id          text not null,
  data        jsonb,
  deleted     boolean not null default false,
  updated_at  timestamptz not null default clock_timestamp(),
  updated_by  uuid default auth.uid(),
  primary key (garage_id, kind, id)
);
alter table public.records drop constraint if exists records_kind_check;
alter table public.records add constraint records_kind_check check (kind in ('settings','customer','invoice','purchase','vehicle','hour'));
create index if not exists records_sync_idx on public.records(garage_id, updated_at);

-- updated_at altijd door de server laten zetten
create or replace function public.touch_record() returns trigger
language plpgsql set search_path = public as $$
begin
  new.updated_at := clock_timestamp();
  new.updated_by := auth.uid();
  return new;
end $$;
drop trigger if exists records_touch on public.records;
create trigger records_touch before insert or update on public.records
  for each row execute function public.touch_record();

-- ---------- Hulpfuncties (voor de beveiligingsregels) ----------
create or replace function public.my_garage() returns uuid
language sql stable security definer set search_path = public as $$
  select garage_id from public.members where user_id = auth.uid()
$$;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid())
$$;

create or replace function public.garage_active() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((select active from public.garages where id = public.my_garage()), false)
$$;

-- Wat de app na het inloggen nodig heeft
create or replace function public.my_context() returns json
language sql stable security definer set search_path = public as $$
  select json_build_object(
    'garage_id', g.id, 'garage_name', g.name, 'plan', g.plan, 'sector', g.sector, 'active', g.active,
    'role', m.role, 'is_admin', public.is_admin())
  from (select auth.uid() as uid) u
  left join public.members m on m.user_id = u.uid
  left join public.garages g on g.id = m.garage_id
$$;

-- ---------- Beheerfuncties (alleen voor beheerders) ----------
drop function if exists public.admin_overview();
create or replace function public.admin_overview()
returns table (id uuid, name text, plan text, sector text, active boolean, note text, created_at timestamptz,
               users text, invoices bigint, last_activity timestamptz)
language sql stable security definer set search_path = public as $$
  select g.id, g.name, g.plan, g.sector, g.active, g.note, g.created_at,
    (select string_agg(m.email, ', ' order by m.email) from public.members m where m.garage_id = g.id),
    (select count(*) from public.records r where r.garage_id = g.id and r.kind = 'invoice' and not r.deleted),
    (select max(r.updated_at) from public.records r where r.garage_id = g.id)
  from public.garages g
  where public.is_admin()
  order by g.created_at desc
$$;

create or replace function public.admin_link_user(p_email text, p_garage uuid, p_role text default 'owner')
returns text
language plpgsql security definer set search_path = public, auth as $$
declare uid uuid;
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  select u.id into uid from auth.users u where lower(u.email) = lower(trim(p_email));
  if uid is null then return 'not_found'; end if;
  insert into public.members (user_id, garage_id, role, email)
    values (uid, p_garage, coalesce(p_role, 'owner'), lower(trim(p_email)))
  on conflict (user_id) do update
    set garage_id = excluded.garage_id, role = excluded.role, email = excluded.email;
  return 'ok';
end $$;

create or replace function public.admin_unlink_user(p_email text) returns text
language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'not allowed'; end if;
  delete from public.members where lower(email) = lower(trim(p_email));
  return 'ok';
end $$;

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

-- ---------- Rechten ----------
revoke all on public.garages, public.members, public.admins, public.records from anon, public;
grant select, insert, update, delete on public.garages to authenticated;
grant select on public.members, public.admins to authenticated;
grant select, insert, update on public.records to authenticated;

revoke execute on function public.my_garage(), public.is_admin(), public.garage_active(), public.my_context(),
  public.admin_overview(), public.admin_link_user(text, uuid, text), public.admin_unlink_user(text),
  public.admin_get_records(uuid, text[]), public.admin_put_record(uuid, text, text, jsonb),
  public.touch_record() from public, anon;
grant execute on function public.my_garage(), public.is_admin(), public.garage_active(), public.my_context(),
  public.admin_overview(), public.admin_link_user(text, uuid, text), public.admin_unlink_user(text),
  public.admin_get_records(uuid, text[]), public.admin_put_record(uuid, text, text, jsonb)
  to authenticated;

-- ---------- Beveiliging per garage (Row Level Security) ----------
alter table public.garages enable row level security;
alter table public.members enable row level security;
alter table public.admins  enable row level security;
alter table public.records enable row level security;

drop policy if exists garages_select on public.garages;
create policy garages_select on public.garages for select to authenticated
  using (id = public.my_garage() or public.is_admin());
drop policy if exists garages_admin_write on public.garages;
create policy garages_admin_write on public.garages for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists members_select on public.members;
create policy members_select on public.members for select to authenticated
  using (user_id = auth.uid() or public.is_admin());

drop policy if exists admins_select on public.admins;
create policy admins_select on public.admins for select to authenticated
  using (user_id = auth.uid());

drop policy if exists records_select on public.records;
create policy records_select on public.records for select to authenticated
  using (garage_id = public.my_garage());
drop policy if exists records_insert on public.records;
create policy records_insert on public.records for insert to authenticated
  with check (garage_id = public.my_garage() and public.garage_active());
drop policy if exists records_update on public.records;
create policy records_update on public.records for update to authenticated
  using (garage_id = public.my_garage() and public.garage_active())
  with check (garage_id = public.my_garage());

-- ---------- Opslag voor scans en foto's ----------
insert into storage.buckets (id, name, public)
  values ('files', 'files', false)
  on conflict (id) do nothing;

drop policy if exists files_select on storage.objects;
create policy files_select on storage.objects for select to authenticated
  using (bucket_id = 'files' and (storage.foldername(name))[1] = public.my_garage()::text);
drop policy if exists files_insert on storage.objects;
create policy files_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'files' and (storage.foldername(name))[1] = public.my_garage()::text and public.garage_active());
drop policy if exists files_update on storage.objects;
create policy files_update on storage.objects for update to authenticated
  using (bucket_id = 'files' and (storage.foldername(name))[1] = public.my_garage()::text and public.garage_active());
drop policy if exists files_delete on storage.objects;
create policy files_delete on storage.objects for delete to authenticated
  using (bucket_id = 'files' and (storage.foldername(name))[1] = public.my_garage()::text and public.garage_active());
