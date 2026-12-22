-- Read-only role check used to show the admin panel after Supabase Auth login.
begin;

create or replace function public.is_colflix_store_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select private.is_store_admin();
$$;

revoke all on function public.is_colflix_store_admin() from public, anon;
grant execute on function public.is_colflix_store_admin() to authenticated;

commit;
