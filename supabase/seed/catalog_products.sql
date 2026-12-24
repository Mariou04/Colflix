-- Initial Colflix catalog supplied by the owner.
-- Re-running this file updates the existing starter Netflix row and inserts
-- only product titles that are not already present.

begin;

update public.catalog_items
set item_type = 'product',
    tag = 'Streaming',
    title = 'Netflix Original X1 mes',
    description = '1 pantalla por 1 mes.',
    price = 15000,
    image_path = '/product-icons/netflix.svg',
    sort_order = 10,
    is_active = true
where item_type = 'product'
  and lower(title) = lower('Netflix 1 pantalla')
  and not exists (
    select 1 from public.catalog_items existing
    where lower(existing.title) = lower('Netflix Original X1 mes')
  );

with products(item_type, tag, title, description, price, image_path, sort_order, is_active) as (
  values
    ('product', 'Streaming', 'Netflix Original X1 mes', '1 pantalla por 1 mes.', 15000, '/product-icons/netflix.svg', 10, true),
    ('product', 'Streaming', 'Netflix Internacional Genérico X27 días', '1 pantalla por 27 días.', 15000, '/product-icons/netflix.svg', 20, true),
    ('product', 'Streaming', 'Disney+ Estándar X1 mes', 'Plan Estándar por 1 mes.', 10000, '/product-icons/disney-plus.svg', 30, true),
    ('product', 'Streaming', 'Disney+ Premium X1 mes', 'Plan Premium por 1 mes.', 15000, '/product-icons/disney-plus.svg', 40, true),
    ('product', 'Streaming', 'Amazon Prime X1 mes', 'Acceso por 1 mes.', 10000, '/product-icons/amazon-prime.svg', 50, true),
    ('product', 'Streaming', 'HBO Max Platino X1 mes', 'Plan Platino por 1 mes.', 10000, '/product-icons/hbo-max.svg', 60, true),
    ('product', 'Streaming', 'Universal+ X1 mes', 'Acceso por 1 mes.', 12000, '/product-icons/universal-plus.svg', 70, true),
    ('product', 'Streaming', 'Apple TV X1 mes', 'Acceso por 1 mes.', 12000, '/product-icons/apple-tv.svg', 80, true),
    ('product', 'Streaming', 'Plex X1 mes', 'Acceso por 1 mes.', 10000, '/product-icons/plex.svg', 90, true),
    ('product', 'Streaming', 'Paramount+ X1 mes', 'Acceso por 1 mes.', 10000, '/product-icons/paramount-plus.svg', 100, true),
    ('product', 'Streaming', 'Viki Rakuten X1 mes', 'Acceso por 1 mes.', 8000, '/product-icons/viki-rakuten.svg', 110, true),
    ('product', 'Streaming', 'Crunchyroll X1 mes', 'Acceso por 1 mes.', 10000, '/product-icons/crunchyroll.svg', 120, true),
    ('product', 'Streaming', 'ViX+ X1 mes', 'Acceso por 1 mes.', 8000, '/product-icons/vix-plus.svg', 130, true),
    ('product', 'Música premium', 'YouTube Premium X1 mes', 'Suscripción Premium por 1 mes.', 15000, '/product-icons/youtube-premium.svg', 140, true),
    ('product', 'Música premium', 'Spotify X1 mes (1 dispositivo)', 'Suscripción para 1 dispositivo por 1 mes.', 15000, '/product-icons/spotify-premium.svg', 150, true),
    ('product', 'TV y deportes', 'IPTV X1 mes (Win+)', 'Acceso a TV en vivo por 1 mes.', 10000, '/product-icons/iptv-win-one.svg', 160, true),
    ('product', 'TV y deportes', 'IPTV X3 meses (Win+)', 'Acceso a TV en vivo por 3 meses.', 20000, '/product-icons/iptv-win-three.svg', 170, true),
    ('product', 'TV y deportes', 'Magis TV X1 mes (con Win+)', 'Acceso por 1 mes con Win+.', 14000, '/product-icons/magis-tv.svg', 180, true),
    ('product', 'TV y deportes', 'DirecTV GO X1 mes (plan full)', 'Plan Full por 1 mes.', 26000, '/product-icons/directv-go.svg', 190, true),
    ('product', 'Diseño', 'Canva X1 mes', 'Acceso por 1 mes.', 12000, '/product-icons/canva.svg', 200, true),
    ('product', 'Otras apps', 'ChatGPT Plus X1 mes', 'Suscripción Plus por 1 mes.', 25000, '/product-icons/chatgpt-plus.svg', 210, true),
    ('product', 'Otras apps', 'Office 365 X12 meses', 'Acceso por 12 meses.', 20000, '/product-icons/office-365.svg', 220, true),
    ('product', 'Otras apps', 'Pornhub Premium X1 mes', 'Suscripción Premium por 1 mes.', 12000, '/product-icons/pornhub-premium.svg', 230, true)
)
insert into public.catalog_items (item_type, tag, title, description, price, image_path, sort_order, is_active)
select products.item_type, products.tag, products.title, products.description,
       products.price, products.image_path, products.sort_order, products.is_active
from products
where not exists (
  select 1
  from public.catalog_items existing
  where lower(existing.title) = lower(products.title)
);

commit;
