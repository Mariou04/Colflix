-- Restore the write access required by the static Colflix admin panel.
-- The admin gate in colflix.html checks its credentials in the browser, so the
-- anon role needs write access to the catalogue, store settings and the
-- catalog-images bucket. This is a casual gate (not real security); migrate the
-- panel to Supabase Auth if stronger protection is required later.

begin;

-- Catalogue: the admin panel creates, edits and deletes products and combos.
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

-- Store settings: banner and seasonal theme updates.
grant select, insert, update on table public.store_settings to anon;

drop policy if exists "Colflix static gate can update store settings" on public.store_settings;
create policy "Colflix static gate can update store settings"
  on public.store_settings for update to anon
  using (true)
  with check (true);

-- Product images stored in the public catalog-images bucket.
do $$
begin
  grant select, insert, update, delete on table storage.objects to anon;
exception when insufficient_privilege then
  raise notice 'Keeping existing storage.objects grants for anon.';
end $$;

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
