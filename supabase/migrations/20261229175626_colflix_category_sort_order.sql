-- Allow the existing Colflix admin panel to save category order changes.
begin;

grant update (sort_order) on table public.catalog_categories to anon, authenticated;

drop policy if exists "Colflix static gate can reorder categories" on public.catalog_categories;
create policy "Colflix static gate can reorder categories"
  on public.catalog_categories for update to anon, authenticated
  using (true)
  with check (true);

commit;
