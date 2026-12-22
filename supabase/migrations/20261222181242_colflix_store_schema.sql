-- Colflix store schema: catalogue, seasonal/banner settings, admin membership,
-- and public product image storage. No sample products are inserted.

begin;

create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

create table public.catalog_items (
  id uuid primary key default gen_random_uuid(),
  item_type text not null check (item_type in ('product', 'combo')),
  tag text not null check (char_length(btrim(tag)) between 1 and 30),
  title text not null check (char_length(btrim(title)) between 1 and 70),
  description text not null check (char_length(btrim(description)) between 1 and 220),
  price numeric(12, 0) not null check (price > 0),
  image_path text,
  is_active boolean not null default true,
  sort_order integer not null default 0 check (sort_order >= 0),
  created_at timestamptz not null default pg_catalog.now(),
  updated_at timestamptz not null default pg_catalog.now()
);

create index catalog_items_storefront_order_idx
  on public.catalog_items (item_type, sort_order, created_at desc)
  where is_active;

create table public.store_settings (
  id smallint primary key default 1 check (id = 1),
  theme text not null default 'christmas'
    check (theme in ('christmas', 'normal', 'halloween')),
  banner_headline text not null default ''
    check (char_length(banner_headline) <= 100),
  banner_description text not null default ''
    check (char_length(banner_description) <= 240),
  featured_combo_id uuid references public.catalog_items(id) on delete set null,
  updated_at timestamptz not null default pg_catalog.now()
);

-- The only initial row contains no demo banner or featured combo.
insert into public.store_settings (id, theme, banner_headline, banner_description)
values (1, 'christmas', '', '')
on conflict (id) do nothing;

create table public.store_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default pg_catalog.now()
);

create or replace function private.is_store_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.store_admins as admins
    where admins.user_id = (select auth.uid())
  );
$$;

revoke all on function private.is_store_admin() from public, anon;
grant execute on function private.is_store_admin() to authenticated;

create or replace function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := pg_catalog.now();
  return new;
end;
$$;

revoke all on function private.set_updated_at() from public, anon;
grant execute on function private.set_updated_at() to authenticated;

create trigger catalog_items_set_updated_at
before update on public.catalog_items
for each row execute function private.set_updated_at();

create trigger store_settings_set_updated_at
before update on public.store_settings
for each row execute function private.set_updated_at();

alter table public.catalog_items enable row level security;
alter table public.store_settings enable row level security;
alter table public.store_admins enable row level security;

revoke all on table public.catalog_items from public, anon, authenticated;
grant select on table public.catalog_items to anon, authenticated;
grant insert, update, delete on table public.catalog_items to authenticated;

create policy "Public can read active Colflix catalogue items"
  on public.catalog_items for select to anon
  using (is_active);

create policy "Signed-in visitors read active items and admins read all"
  on public.catalog_items for select to authenticated
  using (is_active or (select private.is_store_admin()));

create policy "Colflix admins create catalogue items"
  on public.catalog_items for insert to authenticated
  with check ((select private.is_store_admin()));

create policy "Colflix admins update catalogue items"
  on public.catalog_items for update to authenticated
  using ((select private.is_store_admin()))
  with check ((select private.is_store_admin()));

create policy "Colflix admins delete catalogue items"
  on public.catalog_items for delete to authenticated
  using ((select private.is_store_admin()));

revoke all on table public.store_settings from public, anon, authenticated;
grant select on table public.store_settings to anon, authenticated;
grant insert, update on table public.store_settings to authenticated;

create policy "Public can read Colflix store settings"
  on public.store_settings for select to anon, authenticated
  using (true);

create policy "Colflix admins create store settings"
  on public.store_settings for insert to authenticated
  with check ((select private.is_store_admin()));

create policy "Colflix admins update store settings"
  on public.store_settings for update to authenticated
  using ((select private.is_store_admin()))
  with check ((select private.is_store_admin()));

revoke all on table public.store_admins from public, anon, authenticated;

-- Link only the verified Colflix Auth address to the admin role. This lets the
-- account be created through Supabase Auth without storing a password here.
create or replace function private.sync_colflix_admin_membership()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if pg_catalog.lower(coalesce(new.email, '')) = 'colflixstar@gmail.com'
     and new.email_confirmed_at is not null then
    insert into public.store_admins (user_id)
    values (new.id)
    on conflict (user_id) do nothing;
  else
    delete from public.store_admins where user_id = new.id;
  end if;
  return new;
end;
$$;

revoke all on function private.sync_colflix_admin_membership() from public, anon, authenticated;

create trigger colflix_admin_membership_on_auth_insert
after insert on auth.users
for each row execute function private.sync_colflix_admin_membership();

create trigger colflix_admin_membership_on_auth_update
after update of email, email_confirmed_at on auth.users
for each row execute function private.sync_colflix_admin_membership();

-- Include the account if it already exists and its email is confirmed.
insert into public.store_admins (user_id)
select users.id
from auth.users as users
where pg_catalog.lower(users.email) = 'colflixstar@gmail.com'
  and users.email_confirmed_at is not null
on conflict (user_id) do nothing;

insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'catalog-images',
  'catalog-images',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']::text[]
)
on conflict (id) do nothing;

create policy "Colflix admins read catalogue image metadata"
  on storage.objects for select to authenticated
  using (bucket_id = 'catalog-images' and (select private.is_store_admin()));

create policy "Colflix admins upload catalogue images"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'catalog-images' and (select private.is_store_admin()));

create policy "Colflix admins update catalogue images"
  on storage.objects for update to authenticated
  using (bucket_id = 'catalog-images' and (select private.is_store_admin()))
  with check (bucket_id = 'catalog-images' and (select private.is_store_admin()));

create policy "Colflix admins delete catalogue images"
  on storage.objects for delete to authenticated
  using (bucket_id = 'catalog-images' and (select private.is_store_admin()));

commit;
