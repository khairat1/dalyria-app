-- =====================================================================
-- Dalyria V1 - seed: 77 areas of Damascus (16 districts + 61 neighborhoods)
-- Prepared by Claude on 3 Dec 2026 for the developer to REVIEW. NOT RUN yet.
-- Run ONCE, after 001_core_tables.sql (it needs the city 'Damascus').
--
-- IMPORTANT - what is and is not verified:
--  * The 16 districts match the official list of 16 sub-districts of Damascus
--    city, so they are 'verified'.
--  * The 61 neighborhoods are commonly recognized names (your list). Their link
--    to a district is MY PROPOSAL from general knowledge. I could not confirm it
--    from a clean source, so:
--      - 26 neighborhoods have a proposed district  -> 'unverified'
--      - 35 neighborhoods have NO parent            -> 'ambiguous' (shown in
--        the app under "Other Areas - مناطق أخرى", not part of any district)
--    Nothing here is an official classification. Verify first the areas that
--    your first 50 places use (the central ones are all 'ambiguous' for now),
--    then update parent_id + verification_status on the same row; the id
--    never changes, so places keep pointing at it.
--  * English names and aliases are my choice of spelling. Please confirm.
--  * The directional groups (center / west / north...) are NOT stored; they only
--    appear below as comments to keep your original order.
-- =====================================================================

-- 1. The 16 administrative districts
insert into public.areas (city_id, name_ar, name_en, slug, kind, aliases, verification_status)
select c.id, v.name_ar, v.name_en, v.slug, 'district', v.aliases, 'verified'
  from (values
    ('دمشق القديمة', 'Old Damascus', 'old-damascus', array['Old City', 'Ancient Damascus', 'المدينة القديمة', 'الشام القديمة']),
    ('المزة', 'Mezzeh', 'mezzeh', array['Mazzeh', 'Mazzah', 'Mezze', 'Al-Mazzeh']),
    ('كفرسوسة', 'Kafr Sousa', 'kafr-sousa', array['Kafar Souseh', 'Kafr Souseh', 'Kafarsousa', 'Kfar Sousa', 'كفر سوسة']),
    ('دمر', 'Dummar', 'dummar', array['Dumar', 'Dommar', 'Doummar']),
    ('المهاجرين', 'Muhajireen', 'muhajireen', array['Muhajirin', 'Mohajreen', 'Muhajereen', 'Muhajreen']),
    ('الصالحية', 'Salihiyah', 'salihiyah', array['Salhieh', 'Salhiyeh', 'Salihiya', 'Salhiya', 'Al-Salihiyah']),
    ('ركن الدين', 'Rukn al-Din', 'rukn-al-din', array['Rukn Eddine', 'Rokn al-Din', 'Rukn ad-Din', 'Rokn Eddine']),
    ('برزة', 'Barzeh', 'barzeh', array['Barza', 'Barzah', 'Burza']),
    ('ساروجة', 'Sarouja', 'sarouja', array['Saruja', 'Sarujah', 'Saroujah']),
    ('القنوات', 'Qanawat', 'qanawat', array['Kanawat', 'Al-Qanawat']),
    ('الميدان', 'Midan', 'midan', array['Maidan', 'Meidan', 'Meydan', 'Al-Midan']),
    ('الشاغور', 'Shaghour', 'shaghour', array['Shaghur', 'Shaghoor', 'Chaghour', 'Al-Shaghour']),
    ('القدم', 'Qadam', 'qadam', array['Kadam', 'Al-Qadam']),
    ('القابون', 'Qaboun', 'qaboun', array['Qabun', 'Kabun', 'Qaboon', 'Al-Qaboun']),
    ('جوبر', 'Jobar', 'jobar', array['Jowbar', 'Joubar', 'Jawbar']),
    ('اليرموك', 'Yarmouk', 'yarmouk', array['Yarmuk', 'Yarmook', 'Al-Yarmouk'])
  ) as v(name_ar, name_en, slug, aliases)
 cross join (select id from public.cities where name_en = 'Damascus') c;

-- 2. The 61 neighborhoods
-- parent_slug null = no parent = 'ambiguous'; otherwise 'unverified' (proposed).
insert into public.areas (city_id, parent_id, name_ar, name_en, slug, kind, aliases, verification_status)
select c.id, p.id, v.name_ar, v.name_en, v.slug, 'neighborhood', v.aliases,
       case when p.id is null then 'ambiguous' else 'unverified' end
  from (values
    -- Central Damascus - وسط دمشق
    ('المالكي', 'Maliki', 'maliki', null::text, array['Malki', 'Al-Maliki', 'Al Malki']),
    ('أبو رمانة', 'Abu Rummaneh', 'abu-rummaneh', null::text, array['Abu Romaneh', 'Abu Rommaneh', 'Abu Roumaneh', 'Abou Rummaneh']),
    ('الشعلان', 'Shaalan', 'shaalan', null::text, array['Shalan', 'Chaalan']),
    ('الروضة', 'Rawda', 'rawda', null::text, array['Rawdah', 'Rawdha', 'Al-Rawda']),
    ('عفيف', 'Afif', 'afif', null::text, array['Afeef']),
    ('الجسر الأبيض', 'Jisr al-Abyad', 'jisr-al-abyad', null::text, array['Jisr Abyad', 'White Bridge', 'Al-Jisr al-Abyad', 'Jisr Al Abiad']),
    ('المزرعة', 'Mazraa', 'mazraa', null::text, array['Mazraah', 'Al-Mazraa']),
    ('الحمراء', 'Hamra', 'hamra', null::text, array['Hamra Street', 'Al-Hamra', 'Hamraa']),
    ('البرامكة', 'Baramkeh', 'baramkeh', null::text, array['Baramke', 'Baramika', 'Al-Baramkeh']),
    ('الحلبوني', 'Halbouni', 'halbouni', null::text, array['Halbuni', 'Halbooni', 'Al-Halbouni']),
    ('الحجاز', 'Hijaz', 'hijaz', null::text, array['Hejaz', 'Al-Hijaz', 'Hijaz Station']),
    ('القصاع', 'Qassaa', 'qassaa', null::text, array['Qassa', 'Kassaa', 'Al-Qassaa', 'Qasaa']),
    ('العدوي', 'Adawi', 'adawi', null::text, array['Adawy', 'Al-Adwi', 'Adwi']),
    ('القصور', 'Qusour', 'qusour', null::text, array['Qosour', 'Al-Qusour', 'Qousour']),
    ('التجارة', 'Tijara', 'tijara', null::text, array['Tijarah', 'Al-Tijara', 'Tejara']),
    ('البحصة', 'Bahsa', 'bahsa', null::text, array['Bahsah', 'Al-Bahsa', 'Bahsa Square']),
    -- Old Damascus - دمشق القديمة
    ('باب توما', 'Bab Touma', 'bab-touma', 'old-damascus', array['Bab Tuma', 'Bab Toma']),
    ('باب شرقي', 'Bab Sharqi', 'bab-sharqi', 'old-damascus', array['Bab Sharki', 'Eastern Gate', 'Bab Sharqy']),
    ('القيمرية', 'Qaymariyya', 'qaymariyya', 'old-damascus', array['Qaimariyya', 'Kaimariyya', 'Al-Qaymariyya', 'Qaymariyah']),
    ('الأمين', 'Al-Amin', 'al-amin', 'old-damascus', array['Amin', 'Al-Amine', 'Amine']),
    ('الحميدية', 'Hamidiyeh', 'hamidiyeh', 'old-damascus', array['Hamidiyya', 'Hamidiyah', 'Souk Al-Hamidiyeh', 'Al-Hamidiyeh']),
    ('الحريقة', 'Haraiqa', 'haraiqa', 'old-damascus', array['Hariqa', 'Al-Hariqa', 'Haricha', 'Al-Haraiqa']),
    ('العمارة', 'Amara', 'amara', 'old-damascus', array['Amarah', 'Al-Amara', 'Imara', 'Al-Imara']),
    ('البزورية', 'Bzouriyeh', 'bzouriyeh', 'old-damascus', array['Bzourieh', 'Bzuriyya', 'Al-Bzouriyeh', 'Bazouriyeh']),
    ('باب الجابية', 'Bab al-Jabiyeh', 'bab-al-jabiyeh', 'old-damascus', array['Bab Jabiyeh', 'Bab al-Jabiya', 'Bab Jabieh']),
    ('باب سريجة', 'Bab Sreijeh', 'bab-sreijeh', 'old-damascus', array['Bab Srijeh', 'Bab Sriga', 'Bab Sreija', 'Bab Srayjeh']),
    -- Western Damascus - غرب دمشق
    ('مزة فيلات شرقية', 'Mezzeh Villas East', 'mezzeh-villas-east', 'mezzeh', array['Mazzeh Villas East', 'Mezzeh Villat Sharqiyeh', 'Villat Mezzeh East']),
    ('مزة فيلات غربية', 'Mezzeh Villas West', 'mezzeh-villas-west', 'mezzeh', array['Mazzeh Villas West', 'Mezzeh Villat Gharbiyeh', 'Villat Mezzeh West']),
    ('مزة أوتوستراد', 'Mezzeh Autostrad', 'mezzeh-autostrad', 'mezzeh', array['Mezzeh Highway', 'Mazzeh Autostrad', 'Mezzeh Autostrade', 'Mezzeh Freeway']),
    ('مزة جبل', 'Mezzeh Jabal', 'mezzeh-jabal', 'mezzeh', array['Mazzeh Jabal', 'Mezzeh Mountain', 'Jabal Mezzeh']),
    ('مزة 86', 'Mezzeh 86', 'mezzeh-86', 'mezzeh', array['Mazzeh 86']),
    ('الشيخ سعد', 'Sheikh Saad', 'sheikh-saad', null::text, array['Shaikh Saad']),
    ('الربوة', 'Rabweh', 'rabweh', null::text, array['Rabwa', 'Rabwah', 'Al-Rabweh', 'Al-Rabwa']),
    ('اللوان', 'Liwan', 'liwan', null::text, array['Al-Liwan', 'Lewan', 'Al-Lawan']),
    ('مشروع دمر', 'Dummar Project', 'dummar-project', 'dummar', array['Mashrou Dummar', 'Dummar Housing Project', 'Dummar Complex']),
    ('دمر البلد', 'Dummar al-Balad', 'dummar-al-balad', 'dummar', array['Dummar Old Town', 'Dummar Village', 'Dumar al-Balad']),
    ('الورود', 'Al-Wurud', 'al-wurud', 'dummar', array['Warood', 'Al-Warood', 'Wurud', 'Al-Wuroud']),
    ('العرين', 'Al-Areen', 'al-areen', 'dummar', array['Areen', 'Al-Arin', 'Arin', 'Al-Arien']),
    -- Northern Damascus - شمال دمشق
    ('برزة البلد', 'Barzeh al-Balad', 'barzeh-al-balad', 'barzeh', array['Barza al-Balad', 'Barzeh Old Town', 'Barzeh Village']),
    ('مساكن برزة', 'Masaken Barzeh', 'masaken-barzeh', 'barzeh', array['Barzeh Housing', 'Masakin Barzeh', 'Masaken Barza']),
    ('عش الورور', 'Ish al-Warwar', 'ish-al-warwar', 'barzeh', array['Esh al-Warwar', 'Ish Alwarwar', 'Ush al-Warwar', 'Aash al-Warwar']),
    ('الشيخ محي الدين', 'Sheikh Muhyiddin', 'sheikh-muhyiddin', null::text, array['Sheikh Muhi al-Din', 'Sheikh Mohiuddin', 'Shaykh Muhyi ad-Din', 'Muhyiddin']),
    ('أبو جرش', 'Abu Jarash', 'abu-jarash', null::text, array['Abu Jaresh', 'Abu Jarrash', 'Abou Jarash']),
    ('أسد الدين', 'Asad al-Din', 'asad-al-din', null::text, array['Assad al-Din', 'Asaad al-Din', 'Asad ad-Din']),
    ('الشيخ خالد', 'Sheikh Khaled', 'sheikh-khaled', null::text, array['Sheikh Khalid', 'Shaikh Khalid', 'Shaykh Khalid']),
    ('قاسيون', 'Qasioun', 'qasioun', null::text, array['Qasyoun', 'Kasioun', 'Mount Qasioun', 'Jabal Qasioun', 'Qassioun']),
    ('الفيحاء', 'Al-Fayhaa', 'al-fayhaa', null::text, array['Fayha', 'Al-Fayha', 'Fayhaa']),
    -- Southern Damascus - جنوب دمشق
    ('الزاهرة', 'Zahira', 'zahira', null::text, array['Zahra', 'Al-Zahera', 'Zahera', 'Zahirah', 'Al-Zahira']),
    ('باب مصلى', 'Bab Musalla', 'bab-musalla', 'midan', array['Bab Mosalla', 'Bab Msalla', 'Bab Mussalla', 'Bab al-Musalla']),
    ('المجتهد', 'Mujtahid', 'mujtahid', null::text, array['Al-Mujtahed', 'Mujtahed', 'Mojtahed', 'Al-Mujtahid']),
    ('التضامن', 'Tadamon', 'tadamon', null::text, array['Tadamun', 'Al-Tadamon', 'Tadamen']),
    ('نهر عيشة', 'Nahr Aisha', 'nahr-aisha', null::text, array['Nahr Aysha', 'Nahr Aicha', 'Nahr Eisha', 'Naher Aisha']),
    ('العسالي', 'Asali', 'asali', 'qadam', array['Al-Asali', 'Assali', 'Asaly']),
    ('الزهور', 'Zuhur', 'zuhur', null::text, array['Zohour', 'Al-Zuhur', 'Zuhoor', 'Az-Zuhur']),
    ('السويقة', 'Suwayqa', 'suwayqa', null::text, array['Suwaiqa', 'Souwayqa', 'Al-Suwayqa', 'Sweiqa']),
    ('القزاز', 'Qazzaz', 'qazzaz', null::text, array['Kazzaz', 'Al-Qazzaz', 'Qazaz']),
    -- Eastern Damascus - شرق دمشق
    ('الزبلطاني', 'Zablatani', 'zablatani', null::text, array['Zabalatani', 'Zablatany']),
    ('تشرين', 'Tishreen', 'tishreen', null::text, array['Tishrin', 'Tichrine', 'Tishrine']),
    ('جوبر الشرقي', 'Jobar East', 'jobar-east', 'jobar', array['Eastern Jobar', 'Jobar Sharqi', 'Jowbar East']),
    ('جوبر الغربي', 'Jobar West', 'jobar-west', 'jobar', array['Western Jobar', 'Jobar Gharbi', 'Jowbar West']),
    ('ابن عساكر', 'Ibn Asakir', 'ibn-asakir', null::text, array['Ibn Asaker', 'Ibn Assaker'])
  ) as v(name_ar, name_en, slug, parent_slug, aliases)
 cross join (select id from public.cities where name_en = 'Damascus') c
 left join public.areas p
        on p.city_id = c.id and p.kind = 'district' and p.slug = v.parent_slug;

-- 3. Popular Areas: manual ranks 1-20 (districts and neighborhoods; independent of
--    parent and verification status). All other areas keep popular_rank = null.
--    The app shows only the first 8 ranked areas that contain places.
update public.areas a
   set popular_rank = r.rank
  from (values
    ('old-damascus', 1),
    ('bab-touma', 2),
    ('mezzeh', 3),
    ('abu-rummaneh', 4),
    ('maliki', 5),
    ('shaalan', 6),
    ('hamra', 7),
    ('rawda', 8),
    ('qassaa', 9),
    ('kafr-sousa', 10),
    ('midan', 11),
    ('dummar-project', 12),
    ('mazraa', 13),
    ('bab-sharqi', 14),
    ('salihiyah', 15),
    ('muhajireen', 16),
    ('jisr-al-abyad', 17),
    ('adawi', 18),
    ('baramkeh', 19),
    ('sarouja', 20)
  ) as r(slug, rank)
 where a.slug = r.slug
   and a.city_id = (select id from public.cities where name_en = 'Damascus');

-- 4. Check (run it and compare): expected district 16 / 0 / 0 ; neighborhood 0 / 26 / 35
select kind, verification_status, count(*) as total
  from public.areas
 group by kind, verification_status
 order by kind, verification_status;
