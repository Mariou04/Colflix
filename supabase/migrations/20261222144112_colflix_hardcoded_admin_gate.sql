-- Colflix static-site admin gate.
-- The credentials are checked in the browser, so they are only a casual UI gate.
-- Anonymous writes are intentionally enabled for the storefront catalog/settings
-- and catalog-images bucket to let the static admin panel persist without Auth.

begin;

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

grant select, update on table public.store_settings to anon;

drop policy if exists "Colflix static gate can update store settings" on public.store_settings;
create policy "Colflix static gate can update store settings"
  on public.store_settings for update to anon
  using (true)
  with check (true);

grant insert, delete on table storage.objects to anon;

drop policy if exists "Colflix static gate can upload catalogue images" on storage.objects;
create policy "Colflix static gate can upload catalogue images"
  on storage.objects for insert to anon
  with check (bucket_id = 'catalog-images');

drop policy if exists "Colflix static gate can delete catalogue images" on storage.objects;
create policy "Colflix static gate can delete catalogue images"
  on storage.objects for delete to anon
  using (bucket_id = 'catalog-images');

commit;
