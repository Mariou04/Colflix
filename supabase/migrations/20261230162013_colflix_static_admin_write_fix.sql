-- Restore all writes used by the static Colflix admin gate.
-- The browser gate is deliberately simple; these policies keep the existing
-- anon-based workflow working without creating a Supabase Auth account.
begin;

-- Products and combos: create, edit, and delete from the catalogue panel.
grant select, insert, update, delete on table public.catalog_items to anon;

drop policy if exists "Colflix static gate can create catalogue items" on public.catalog_items;
create policy "Colflix static gate can create catalogue items"
  on public.catalog_items for insert to anon
  with check (true);

drop policy if exists "Colflix static gate can update catalogue items" on public.catalog_items;
create policy "Colflix static gate can update catalogue items"
  on public.catalog_items for update to anon
  using (true)
  with check (true);

drop policy if exists "Colflix static gate can delete catalogue items" on public.catalog_items;
create policy "Colflix static gate can delete catalogue items"
  on public.catalog_items for delete to anon
  using (true);

-- The panel updates banner and theme settings as well as the catalogue.
grant select, insert, update on table public.store_settings to anon;

drop policy if exists "Colflix static gate can update store settings" on public.store_settings;
create policy "Colflix static gate can update store settings"
  on public.store_settings for update to anon
  using (true)
  with check (true);

-- Category creation and deletion. Category ordering only updates sort_order.
grant select, insert, delete on table public.catalog_categories to anon, authenticated;
grant update (sort_order) on table public.catalog_categories to anon, authenticated;

drop policy if exists "Public can read Colflix categories" on public.catalog_categories;
create policy "Public can read Colflix categories"
  on public.catalog_categories for select to anon, authenticated
  using (true);

drop policy if exists "Colflix static gate can create categories" on public.catalog_categories;
create policy "Colflix static gate can create categories"
  on public.catalog_categories for insert to anon, authenticated
  with check (true);

drop policy if exists "Colflix static gate can reorder categories" on public.catalog_categories;
create policy "Colflix static gate can reorder categories"
  on public.catalog_categories for update to anon, authenticated
  using (true)
  with check (true);

drop policy if exists "Colflix static gate can delete categories" on public.catalog_categories;
create policy "Colflix static gate can delete categories"
  on public.catalog_categories for delete to anon, authenticated
  using (true);

-- Combo image uploads use upsert. Supabase Storage requires SELECT as well as
-- INSERT and UPDATE for those replacements; the missing SELECT policy was the
-- reason combo photos were rejected even when ordinary product uploads worked.
do $$
begin
  grant select, insert, update, delete on table storage.objects to anon;
exception when insufficient_privilege then
  raise notice 'Storage table grants are managed by Supabase; keeping existing grants.';
end $$;

drop policy if exists "Colflix static gate can read catalogue images" on storage.objects;
create policy "Colflix static gate can read catalogue images"
  on storage.objects for select to anon
  using (bucket_id = 'catalog-images');

drop policy if exists "Colflix static gate can upload catalogue images" on storage.objects;
create policy "Colflix static gate can upload catalogue images"
  on storage.objects for insert to anon
  with check (bucket_id = 'catalog-images');

drop policy if exists "Colflix static gate can update catalogue images" on storage.objects;
create policy "Colflix static gate can update catalogue images"
  on storage.objects for update to anon
  using (bucket_id = 'catalog-images')
  with check (bucket_id = 'catalog-images');

drop policy if exists "Colflix static gate can delete catalogue images" on storage.objects;
create policy "Colflix static gate can delete catalogue images"
  on storage.objects for delete to anon
  using (bucket_id = 'catalog-images');

commit;
