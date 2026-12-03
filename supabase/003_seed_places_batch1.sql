-- =====================================================================
-- Dalyria V1 - first places (batch 1, 6 places) - 3 Dec 2026
-- Run AFTER 001 and 002. Safe to run twice (skips places that already exist).
-- Data comes from the developer (names, areas, coordinates). Not yet verified
-- on the ground: last_verified_at stays empty on purpose.
-- Category choice: shawarma -> 'Fast food' (there is no Shawarma category).
-- =====================================================================
insert into public.places (category_id, area_id, name_ar, name_en, latitude, longitude)
select c.id, a.id, v.name_ar, v.name_en, v.latitude, v.longitude
  from (values
    ('شاورما أبو راتب', 'Abu Rateb', 'Fast food', 'shaalan', 33.518188, 36.290453),
    ('حلويات داوود إخوان', 'Daoud Brothers Sweets', 'Sweets', 'midan', 33.494188, 36.298516),
    ('غولدن بيكري', 'Golden Bakery', 'Bakeries', 'mezzeh', 33.505713, 36.262141),
    ('مطعم ست الشام', 'Set Al Sham', 'Restaurants', 'abu-rummaneh', 33.514988, 36.285516),
    ('مطعم حارتنا', 'Haretna', 'Restaurants', 'bab-touma', 33.512588, 36.316172),
    ('كريزي كارت', 'Crazy Cart', 'Fast food', 'shaalan', 33.517738, 36.290391)
  ) as v(name_ar, name_en, category_en, area_slug, latitude, longitude)
  join public.categories c on c.name_en = v.category_en
  join public.areas a on a.slug = v.area_slug
   and a.city_id = (select id from public.cities where name_en = 'Damascus')
 where not exists (
   select 1 from public.places p where p.name_ar = v.name_ar and p.area_id = a.id
 );

-- Check: expected 6 rows
select p.name_ar, c.name_en as category, a.name_en as area, p.latitude, p.longitude
  from public.places p
  join public.categories c on c.id = p.category_id
  join public.areas a on a.id = p.area_id
 order by p.id;
