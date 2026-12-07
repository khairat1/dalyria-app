-- =====================================================================
-- Dalyria - SAMPLE places for testing and the demo (44 places) - 7 Dec 2026
-- These places are NOT REAL: invented names, addresses and phone numbers,
-- and pins placed near the middle of each area. Every sample row is marked
-- with google_maps_url = 'sample-data'. Run AFTER 001, 002 and 003.
-- Safe to run twice (skips rows that already exist).
--
-- REMOVE all sample data before real use (also removes their hours):
--   delete from public.places where google_maps_url = 'sample-data';
-- =====================================================================
insert into public.places
  (category_id, area_id, name_ar, name_en, latitude, longitude,
   address_ar, address_en, phone, price_level,
   description_ar, description_en, is_new, is_trending, google_maps_url)
select c.id, a.id, v.name_ar, v.name_en, v.latitude, v.longitude,
       v.address_ar, v.address_en, v.phone, v.price_level,
       v.description_ar, v.description_en, v.is_new, v.is_trending, 'sample-data'
  from (values
    ('مطعم النرجس', 'Narjes Restaurant', 'Restaurants', 'shaalan', 33.517507, 36.289522, 'شارع بغداد، الشعلان', 'Baghdad Street, Shaalan', '+963 11 100 1000', 1, 'مطعم يقدّم المأكولات الشامية التقليدية في أجواء عائلية هادئة.', 'A restaurant serving traditional Damascene dishes in a calm family setting.', true, true),
    ('مقهى النوفرة', 'Nawfara Cafe', 'Cafes', 'abu-rummaneh', 33.515423, 36.283803, 'شارع الجلاء، أبو رمانة', 'Jalaa Street, Abu Rummaneh', '+963 11 107 1137', 2, 'مقهى مريح للقهوة والشاي والجلسات الهادئة مع الأصدقاء.', 'A relaxed cafe for coffee, tea and quiet time with friends.', false, false),
    ('حلويات الشام', 'Al Sham Sweets', 'Sweets', 'maliki', 33.5201, 36.279624, 'شارع 29 أيار، المالكي', '29 Ayyar Street, Maliki', '+963 11 114 1274', 3, 'حلويات شرقية طازجة تُحضَّر يومياً بالسمن العربي والفستق.', 'Fresh oriental sweets made daily with pistachio and ghee.', false, false),
    ('مخبز الأمل', 'Al Amal Bakery', 'Bakeries', 'mezzeh', 33.498762, 36.250021, 'شارع الثورة، المزة', 'Thawra Street, Mezzeh', '+963 11 121 1411', 1, 'مخبوزات طازجة من الفرن كل صباح: خبز، معجنات وكعك.', 'Fresh bread, pastries and ka''ak baked every morning.', false, false),
    ('عصائر الفردوس', 'Firdaws Juices', 'Juices', 'old-damascus', 33.510205, 36.306814, 'شارع الحمرا، دمشق القديمة', 'Hamra Street, Old Damascus', '+963 11 128 1548', 2, 'عصائر طبيعية طازجة وكوكتيل فواكه على مدار اليوم.', 'Fresh natural juices and fruit cocktails all day.', false, false),
    ('برغر الشام', 'Sham Burger', 'Fast food', 'bab-touma', 33.511396, 36.314054, 'شارع العابد، باب توما', 'Abed Street, Bab Touma', '+963 11 135 1685', 3, 'وجبات سريعة لذيذة وخدمة سريعة للطلب والاستلام.', 'Tasty fast meals with quick service for dine-in and takeaway.', false, false),
    ('مشاوي الغوطة', 'Ghouta Grills', 'Grills', 'hamra', 33.515789, 36.296915, 'شارع مأمون، الحمراء', 'Mamoun Street, Hamra', '+963 11 142 1822', 1, 'مشاوي على الفحم من اللحم والدجاج مع المقبلات الشامية.', 'Charcoal-grilled meat and chicken with Damascene starters.', false, false),
    ('فطور الصباح', 'Sabah Breakfast', 'Breakfast', 'rawda', 33.519447, 36.274225, 'شارع بيروت، الروضة', 'Beirut Street, Rawda', '+963 11 149 1959', 2, 'فطور شامي كامل: فول، حمص، فتة ومناقيش.', 'A full Damascene breakfast: foul, hummus, fatteh and manakish.', false, true),
    ('مطعم بيت الياسمين', 'Jasmine House', 'Restaurants', 'qassaa', 33.529357, 36.319254, 'شارع الملك فيصل، القصاع', 'King Faisal Street, Qassaa', '+963 11 156 2096', 3, 'مطعم يقدّم المأكولات الشامية التقليدية في أجواء عائلية هادئة.', 'A restaurant serving traditional Damascene dishes in a calm family setting.', false, false),
    ('مقهى الورد', 'Al Ward Cafe', 'Cafes', 'midan', 33.494216, 36.298211, 'شارع الشهبندر، الميدان', 'Shahbandar Street, Midan', '+963 11 163 2233', 1, 'مقهى مريح للقهوة والشاي والجلسات الهادئة مع الأصدقاء.', 'A relaxed cafe for coffee, tea and quiet time with friends.', true, false),
    ('حلويات السلطان', 'Al Sultan Sweets', 'Sweets', 'kafr-sousa', 33.494334, 36.27473, 'شارع بغداد، كفرسوسة', 'Baghdad Street, Kafr Sousa', '+963 11 170 2370', 2, 'حلويات شرقية طازجة تُحضَّر يومياً بالسمن العربي والفستق.', 'Fresh oriental sweets made daily with pistachio and ghee.', false, false),
    ('مخبز السنابل', 'Sanabel Bakery', 'Bakeries', 'salihiyah', 33.527004, 36.295911, 'شارع الجلاء، الصالحية', 'Jalaa Street, Salihiyah', '+963 11 177 2507', 3, 'مخبوزات طازجة من الفرن كل صباح: خبز، معجنات وكعك.', 'Fresh bread, pastries and ka''ak baked every morning.', false, false),
    ('عصائر الربيع', 'Al Rabee Juices', 'Juices', 'muhajireen', 33.529004, 36.28893, 'شارع 29 أيار، المهاجرين', '29 Ayyar Street, Muhajireen', '+963 11 184 2644', 1, 'عصائر طبيعية طازجة وكوكتيل فواكه على مدار اليوم.', 'Fresh natural juices and fruit cocktails all day.', false, false),
    ('وجبات سريعة 24', 'Quick Bites 24', 'Fast food', 'mazraa', 33.499464, 36.295885, 'شارع الثورة، المزرعة', 'Thawra Street, Mazraa', '+963 11 191 2781', 2, 'وجبات سريعة لذيذة وخدمة سريعة للطلب والاستلام.', 'Tasty fast meals with quick service for dine-in and takeaway.', false, false),
    ('مشاوي أبو علي', 'Abu Ali Grills', 'Grills', 'dummar-project', 33.532106, 36.235228, 'شارع الحمرا، مشروع دمر', 'Hamra Street, Dummar Project', '+963 11 198 2918', 3, 'مشاوي على الفحم من اللحم والدجاج مع المقبلات الشامية.', 'Charcoal-grilled meat and chicken with Damascene starters.', false, true),
    ('فطور الحارة', 'Hara Breakfast', 'Breakfast', 'bab-sharqi', 33.510989, 36.318843, 'شارع العابد، باب شرقي', 'Abed Street, Bab Sharqi', '+963 11 205 3055', 1, 'فطور شامي كامل: فول، حمص، فتة ومناقيش.', 'A full Damascene breakfast: foul, hummus, fatteh and manakish.', false, false),
    ('مطعم الشامي الأصيل', 'Al Shami Al Aseel', 'Restaurants', 'shaalan', 33.518134, 36.289276, 'شارع مأمون، الشعلان', 'Mamoun Street, Shaalan', '+963 11 212 3192', 2, 'مطعم يقدّم المأكولات الشامية التقليدية في أجواء عائلية هادئة.', 'A restaurant serving traditional Damascene dishes in a calm family setting.', false, false),
    ('مقهى قاسيون', 'Qasioun Cafe', 'Cafes', 'abu-rummaneh', 33.513767, 36.284177, 'شارع بيروت، أبو رمانة', 'Beirut Street, Abu Rummaneh', '+963 11 219 3329', 3, 'مقهى مريح للقهوة والشاي والجلسات الهادئة مع الأصدقاء.', 'A relaxed cafe for coffee, tea and quiet time with friends.', false, false),
    ('حلويات القمر', 'Al Qamar Sweets', 'Sweets', 'maliki', 33.520505, 36.279797, 'شارع الملك فيصل، المالكي', 'King Faisal Street, Maliki', '+963 11 226 3466', 1, 'حلويات شرقية طازجة تُحضَّر يومياً بالسمن العربي والفستق.', 'Fresh oriental sweets made daily with pistachio and ghee.', true, false),
    ('مخبز الريف', 'Al Reef Bakery', 'Bakeries', 'mezzeh', 33.49948, 36.25024, 'شارع الشهبندر، المزة', 'Shahbandar Street, Mezzeh', '+963 11 233 3603', 2, 'مخبوزات طازجة من الفرن كل صباح: خبز، معجنات وكعك.', 'Fresh bread, pastries and ka''ak baked every morning.', false, false),
    ('عصائر المنتزه', 'Muntazah Juices', 'Juices', 'old-damascus', 33.511369, 36.306439, 'شارع بغداد، دمشق القديمة', 'Baghdad Street, Old Damascus', '+963 11 240 3740', 3, 'عصائر طبيعية طازجة وكوكتيل فواكه على مدار اليوم.', 'Fresh natural juices and fruit cocktails all day.', false, false),
    ('شاورما الأصيل', 'Al Aseel Shawarma', 'Fast food', 'bab-touma', 33.513424, 36.315757, 'شارع الجلاء، باب توما', 'Jalaa Street, Bab Touma', '+963 11 247 3877', 1, 'وجبات سريعة لذيذة وخدمة سريعة للطلب والاستلام.', 'Tasty fast meals with quick service for dine-in and takeaway.', false, true),
    ('مشاوي الجبل', 'Al Jabal Grills', 'Grills', 'hamra', 33.515283, 36.296208, 'شارع 29 أيار، الحمراء', '29 Ayyar Street, Hamra', '+963 11 254 4014', 2, 'مشاوي على الفحم من اللحم والدجاج مع المقبلات الشامية.', 'Charcoal-grilled meat and chicken with Damascene starters.', false, false),
    ('فول وحمص بيت الشام', 'Foul & Hummus House', 'Breakfast', 'rawda', 33.520571, 36.27605, 'شارع الثورة، الروضة', 'Thawra Street, Rawda', '+963 11 261 4151', 3, 'فطور شامي كامل: فول، حمص، فتة ومناقيش.', 'A full Damascene breakfast: foul, hummus, fatteh and manakish.', false, false),
    ('مطعم سنديان', 'Sindyan Restaurant', 'Restaurants', 'qassaa', 33.529642, 36.317406, 'شارع الحمرا، القصاع', 'Hamra Street, Qassaa', '+963 11 268 4288', 1, 'مطعم يقدّم المأكولات الشامية التقليدية في أجواء عائلية هادئة.', 'A restaurant serving traditional Damascene dishes in a calm family setting.', false, false),
    ('مقهى الياسمين', 'Yasmin Cafe', 'Cafes', 'midan', 33.495344, 36.297431, 'شارع العابد، الميدان', 'Abed Street, Midan', '+963 11 275 4425', 2, 'مقهى مريح للقهوة والشاي والجلسات الهادئة مع الأصدقاء.', 'A relaxed cafe for coffee, tea and quiet time with friends.', false, false),
    ('حلويات عسل', 'Asal Sweets', 'Sweets', 'kafr-sousa', 33.492771, 36.27672, 'شارع مأمون، كفرسوسة', 'Mamoun Street, Kafr Sousa', '+963 11 282 4562', 3, 'حلويات شرقية طازجة تُحضَّر يومياً بالسمن العربي والفستق.', 'Fresh oriental sweets made daily with pistachio and ghee.', false, false),
    ('مخبز الفرن الحجري', 'Stone Oven Bakery', 'Bakeries', 'salihiyah', 33.525026, 36.296469, 'شارع بيروت، الصالحية', 'Beirut Street, Salihiyah', '+963 11 289 4699', 1, 'مخبوزات طازجة من الفرن كل صباح: خبز، معجنات وكعك.', 'Fresh bread, pastries and ka''ak baked every morning.', true, false),
    ('عصائر البرتقال', 'Orange Juices', 'Juices', 'muhajireen', 33.52871, 36.290471, 'شارع الملك فيصل، المهاجرين', 'King Faisal Street, Muhajireen', '+963 11 296 4836', 2, 'عصائر طبيعية طازجة وكوكتيل فواكه على مدار اليوم.', 'Fresh natural juices and fruit cocktails all day.', false, true),
    ('ساندويش الزاوية', 'Zawiya Sandwich', 'Fast food', 'mazraa', 33.500741, 36.295204, 'شارع الشهبندر، المزرعة', 'Shahbandar Street, Mazraa', '+963 11 303 4973', 3, 'وجبات سريعة لذيذة وخدمة سريعة للطلب والاستلام.', 'Tasty fast meals with quick service for dine-in and takeaway.', false, false),
    ('مشاوي الفحم', 'Charcoal Grills', 'Grills', 'dummar-project', 33.534051, 36.234478, 'شارع بغداد، مشروع دمر', 'Baghdad Street, Dummar Project', '+963 11 310 5110', 1, 'مشاوي على الفحم من اللحم والدجاج مع المقبلات الشامية.', 'Charcoal-grilled meat and chicken with Damascene starters.', false, false),
    ('فطور بيت جدي', 'Grandpa''s Breakfast', 'Breakfast', 'bab-sharqi', 33.511147, 36.319464, 'شارع الجلاء، باب شرقي', 'Jalaa Street, Bab Sharqi', '+963 11 317 5247', 2, 'فطور شامي كامل: فول، حمص، فتة ومناقيش.', 'A full Damascene breakfast: foul, hummus, fatteh and manakish.', false, false),
    ('مطعم ورد الشام', 'Ward Al Sham', 'Restaurants', 'shaalan', 33.518224, 36.290377, 'شارع 29 أيار، الشعلان', '29 Ayyar Street, Shaalan', '+963 11 324 5384', 3, 'مطعم يقدّم المأكولات الشامية التقليدية في أجواء عائلية هادئة.', 'A restaurant serving traditional Damascene dishes in a calm family setting.', false, false),
    ('مقهى سكرة', 'Sukkara Cafe', 'Cafes', 'abu-rummaneh', 33.515952, 36.286245, 'شارع الثورة، أبو رمانة', 'Thawra Street, Abu Rummaneh', '+963 11 331 5521', 1, 'مقهى مريح للقهوة والشاي والجلسات الهادئة مع الأصدقاء.', 'A relaxed cafe for coffee, tea and quiet time with friends.', false, false),
    ('حلويات الأمير', 'Al Amir Sweets', 'Sweets', 'maliki', 33.519927, 36.28046, 'شارع الحمرا، المالكي', 'Hamra Street, Maliki', '+963 11 338 5658', 2, 'حلويات شرقية طازجة تُحضَّر يومياً بالسمن العربي والفستق.', 'Fresh oriental sweets made daily with pistachio and ghee.', false, false),
    ('مخبز الخير', 'Al Khair Bakery', 'Bakeries', 'mezzeh', 33.49877, 36.250564, 'شارع العابد، المزة', 'Abed Street, Mezzeh', '+963 11 345 5795', 3, 'مخبوزات طازجة من الفرن كل صباح: خبز، معجنات وكعك.', 'Fresh bread, pastries and ka''ak baked every morning.', false, true),
    ('عصائر الواحة', 'Al Waha Juices', 'Juices', 'old-damascus', 33.511912, 36.308381, 'شارع مأمون، دمشق القديمة', 'Mamoun Street, Old Damascus', '+963 11 352 5932', 1, 'عصائر طبيعية طازجة وكوكتيل فواكه على مدار اليوم.', 'Fresh natural juices and fruit cocktails all day.', true, false),
    ('فلافل الحارة', 'Hara Falafel', 'Fast food', 'bab-touma', 33.513501, 36.314597, 'شارع بيروت، باب توما', 'Beirut Street, Bab Touma', '+963 11 359 6069', 2, 'وجبات سريعة لذيذة وخدمة سريعة للطلب والاستلام.', 'Tasty fast meals with quick service for dine-in and takeaway.', false, false),
    ('مشاوي الأصالة', 'Asala Grills', 'Grills', 'hamra', 33.51568, 36.296472, 'شارع الملك فيصل، الحمراء', 'King Faisal Street, Hamra', '+963 11 366 6206', 3, 'مشاوي على الفحم من اللحم والدجاج مع المقبلات الشامية.', 'Charcoal-grilled meat and chicken with Damascene starters.', false, false),
    ('فطور الفجر', 'Fajr Breakfast', 'Breakfast', 'rawda', 33.519163, 36.274893, 'شارع الشهبندر، الروضة', 'Shahbandar Street, Rawda', '+963 11 373 6343', 1, 'فطور شامي كامل: فول، حمص، فتة ومناقيش.', 'A full Damascene breakfast: foul, hummus, fatteh and manakish.', false, false),
    ('مطعم المشرق', 'Al Mashriq Restaurant', 'Restaurants', 'qassaa', 33.528071, 36.316928, 'شارع بغداد، القصاع', 'Baghdad Street, Qassaa', '+963 11 380 6480', 2, 'مطعم يقدّم المأكولات الشامية التقليدية في أجواء عائلية هادئة.', 'A restaurant serving traditional Damascene dishes in a calm family setting.', false, false),
    ('مقهى الحارة', 'Al Hara Cafe', 'Cafes', 'midan', 33.492765, 36.299251, 'شارع الجلاء، الميدان', 'Jalaa Street, Midan', '+963 11 387 6617', 3, 'مقهى مريح للقهوة والشاي والجلسات الهادئة مع الأصدقاء.', 'A relaxed cafe for coffee, tea and quiet time with friends.', false, false),
    ('بقلاوة الشرق', 'Sharq Baklava', 'Sweets', 'kafr-sousa', 33.491962, 36.275293, 'شارع 29 أيار، كفرسوسة', '29 Ayyar Street, Kafr Sousa', '+963 11 394 6754', 1, 'حلويات شرقية طازجة تُحضَّر يومياً بالسمن العربي والفستق.', 'Fresh oriental sweets made daily with pistachio and ghee.', false, true),
    ('بيت الخبز', 'Bread House', 'Bakeries', 'salihiyah', 33.525695, 36.29754, 'شارع الثورة، الصالحية', 'Thawra Street, Salihiyah', '+963 11 401 6891', 2, 'مخبوزات طازجة من الفرن كل صباح: خبز، معجنات وكعك.', 'Fresh bread, pastries and ka''ak baked every morning.', false, false)
  ) as v(name_ar, name_en, category_en, area_slug, latitude, longitude,
         address_ar, address_en, phone, price_level,
         description_ar, description_en, is_new, is_trending)
  join public.categories c on c.name_en = v.category_en
  join public.areas a on a.slug = v.area_slug
   and a.city_id = (select id from public.cities where name_en = 'Damascus')
 where not exists (
   select 1 from public.places p where p.name_ar = v.name_ar and p.area_id = a.id
 );

-- Opening hours for the sample places: every day 10:00-23:00, Friday 12:00-23:00.
insert into public.opening_hours (place_id, day_of_week, opens_at, closes_at)
select p.id, d.day,
       case when d.day = 5 then time '12:00' else time '10:00' end,
       time '23:00'
  from public.places p
 cross join generate_series(0, 6) as d(day)
 where p.google_maps_url = 'sample-data'
   and not exists (select 1 from public.opening_hours h where h.place_id = p.id);

-- Check: expected 44 sample places, 308 hours rows
select (select count(*) from public.places where google_maps_url = 'sample-data') as sample_places,
       (select count(*) from public.opening_hours h
          join public.places p on p.id = h.place_id
         where p.google_maps_url = 'sample-data') as hours_rows;
