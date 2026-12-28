-- Organize Colflix products into storefront categories and assign the current catalogue.
begin;

create table if not exists public.catalog_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(btrim(name)) between 2 and 48),
  sort_order integer not null default 0 check (sort_order >= 0),
  created_at timestamptz not null default pg_catalog.now(),
  updated_at timestamptz not null default pg_catalog.now()
);

create unique index if not exists catalog_categories_name_ci_idx
  on public.catalog_categories (lower(btrim(name)));

create index if not exists catalog_categories_order_idx
  on public.catalog_categories (sort_order, name);

alter table public.catalog_items
  add column if not exists category_id uuid references public.catalog_categories(id) on delete set null;

create index if not exists catalog_items_category_order_idx
  on public.catalog_items (category_id, sort_order, created_at desc)
  where is_active;

drop trigger if exists catalog_categories_set_updated_at on public.catalog_categories;
create trigger catalog_categories_set_updated_at
before update on public.catalog_categories
for each row execute function private.set_updated_at();

alter table public.catalog_categories enable row level security;
revoke all on table public.catalog_categories from public, anon, authenticated;
grant select, insert on table public.catalog_categories to anon, authenticated;

drop policy if exists "Public can read Colflix categories" on public.catalog_categories;
create policy "Public can read Colflix categories"
  on public.catalog_categories for select to anon, authenticated
  using (true);

drop policy if exists "Colflix static gate can create categories" on public.catalog_categories;
create policy "Colflix static gate can create categories"
  on public.catalog_categories for insert to anon, authenticated
  with check (true);

insert into public.catalog_categories (name, sort_order)
values
  ('Series y películas', 10),
  ('Música', 20),
  ('TV en vivo y deportes', 30),
  ('Diseño y creatividad', 40),
  ('Trabajo y productividad', 50),
  ('Inteligencia artificial', 60),
  ('Otras apps', 70)
on conflict do nothing;

update public.catalog_items as item
set category_id = category.id
from public.catalog_categories as category
where category.name = case
  when item.item_type = 'combo'
    or item.title ilike any (array[
      'Netflix%', 'Disney+%', 'Amazon Prime%', 'HBO Max%', 'Universal+%',
      'Apple TV%', 'Plex%', 'Paramount+%', 'Viki%', 'Crunchyroll%', 'ViX+%', 'Mubi%'
    ]) then 'Series y películas'
  when item.title ilike 'YouTube %' or item.title ilike 'Spotify %' then 'Música'
  when item.title ilike 'IPTV%' or item.title ilike 'Magis TV%' or item.title ilike 'DirecTV GO%' or item.title ilike 'Flujo TV%' then 'TV en vivo y deportes'
  when item.title ilike 'Canva %' then 'Diseño y creatividad'
  when item.title ilike 'Office 365 %' then 'Trabajo y productividad'
  when item.title ilike 'ChatGPT %' then 'Inteligencia artificial'
  else 'Otras apps'
end;

commit;
