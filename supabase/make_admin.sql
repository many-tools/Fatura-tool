-- Maak jezelf beheerder. Vervang het e-mailadres door het adres waarmee je in Supabase
-- (Authentication → Users) een gebruiker voor jezelf hebt aangemaakt, en klik op Run.
insert into public.admins (user_id)
select id from auth.users where lower(email) = lower('JOUW@EMAIL.NL')
on conflict do nothing;

-- Controle: hier moet je e-mailadres verschijnen.
select u.email from public.admins a join auth.users u on u.id = a.user_id;
