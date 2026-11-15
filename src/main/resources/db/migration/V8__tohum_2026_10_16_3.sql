-- Üretildi: tools/make_seed.py. Kaynak: data/snapshot/2026-10-16-3-picks.json (marketfiyati.org.tr, 2026-10-16T18:29:25).
-- Önce eski tohum silinir (yabancı anahtar sırasıyla), sonra hepsi yeniden yazılır.

DELETE FROM recipe_ingredient;
DELETE FROM recipe;
DELETE FROM price_snapshot;
DELETE FROM ingredient_product;
DELETE FROM product;
DELETE FROM ingredient;
DELETE FROM store_chain;

INSERT INTO store_chain (code, name) VALUES
  ('a101', 'A101'),
  ('bim', 'BİM'),
  ('carrefour', 'CarrefourSA'),
  ('hakmar', 'Hakmar'),
  ('migros', 'Migros'),
  ('sok', 'ŞOK'),
  ('tarim_kredi', 'Tarım Kredi');

INSERT INTO ingredient (name, is_staple) VALUES
  ('Kuru fasulye', FALSE),
  ('Soğan', FALSE),
  ('Dana kuşbaşı', FALSE),
  ('Tereyağı', FALSE),
  ('Biber salçası', FALSE),
  ('Domates salçası', FALSE),
  ('Süt', FALSE),
  ('Domates', FALSE),
  ('Patates', FALSE),
  ('Havuç', FALSE),
  ('Sivri biber', FALSE),
  ('Yumurta', FALSE),
  ('Kırmızı mercimek', FALSE),
  ('Pirinç', FALSE),
  ('Arpa şehriye', FALSE),
  ('Tavuk göğsü', FALSE),
  ('Kapya biber', FALSE),
  ('Toz şeker', FALSE),
  ('Buğday nişastası', FALSE),
  ('Un', FALSE),
  ('Kuru maya', FALSE),
  ('Domates sos', FALSE),
  ('Kaşar peyniri', FALSE),
  ('Mozzarella', FALSE),
  ('Sucuk', FALSE),
  ('Mısır konservesi', FALSE),
  ('Dilimli zeytin', FALSE),
  ('Sarımsak', FALSE),
  ('Noodle', FALSE),
  ('Soya sosu', FALSE),
  ('Zencefil', FALSE),
  ('Taze soğan', FALSE),
  ('Susam yağı', FALSE),
  ('Soya filizi', FALSE),
  ('Kültür mantarı', FALSE),
  ('Kavurma', FALSE),
  ('Krema', FALSE),
  ('Esmer şeker', FALSE),
  ('Tavuk but', FALSE),
  ('Mor soğan', FALSE),
  ('Kabak', FALSE),
  ('Sıvı yağ', TRUE),
  ('Zeytinyağı', TRUE),
  ('Tuz', TRUE),
  ('Kimyon', TRUE),
  ('Karabiber', TRUE),
  ('Toz kırmızı biber', TRUE),
  ('Kuru kırmızı biber', TRUE),
  ('Su', TRUE),
  ('Pul biber', TRUE),
  ('Et suyu tableti', TRUE),
  ('Limon suyu', TRUE),
  ('Kuru nane', TRUE),
  ('Tarçın', TRUE),
  ('Kekik', TRUE),
  ('Fesleğen', TRUE),
  ('Kabartma tozu', TRUE),
  ('Susam', TRUE),
  ('Tavuk baharatı', TRUE),
  ('Sirke', TRUE);

INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES
  ('3WCC', 'Kuru Fasulye 1 Kg', 'Markasız', '1 KG', FALSE),
  ('1YA7', 'Yurt Kuru Fasulye 400 Gr', 'Yurt', '400 GR', FALSE),
  ('034U', 'Saban Kuru Fasulye 1 Kg', 'Saban', '1 KG', FALSE),
  ('0WV5', 'Anadolu Mutfağı Kuru Fasulye 1 Kg', 'Anadolu Mutfağı', '1 KG', FALSE),
  ('003P', 'Rençber Sıra Fasulye 1 Kg', 'Rençber', '1 KG', FALSE),
  ('0BAF', 'Tarım Kredi Fasulye 8 Mm 1 Kg', 'Tarım Kredi', '1 KG', FALSE),
  ('1YYM', 'Kuru Soğan Dökme 1 Kg', 'Markasız', '1 KG', TRUE),
  ('0I1A', 'Donuk Dana Kuşbaşı 400 Gr', 'Tarım Kredi', '400 GR', FALSE),
  ('0WL0', 'Lezzetlim Dana Kuşbaşı 400 Gr', 'Lezzetlim', '400 GR', FALSE),
  ('01RG', 'Emin Dana Kuşbaşı Et 400 Gr', 'Emin', '400 GR', FALSE),
  ('0PB2', 'Uzman Kasap Dana Kuşbaşı 300 Gr', 'Uzman Kasap', '300 GR', FALSE),
  ('0ZWJ', 'Kombinet Dana Kuşbaşı 400 Gr', 'Kombinet', '400 GR', FALSE),
  ('2ACU', 'Haket Yemeklik Dana Kuşbaşı 1 Kg', 'Haket', '1 KG', FALSE),
  ('1WSJ', 'Sek Tereyağı 100 Gr', 'Sek', '100 GR', FALSE),
  ('0SZ1', 'Milkten Tereyağı 250 Gr', 'Milkten', '250 GR', FALSE),
  ('035D', 'Mis Tereyağı 250 Gr', 'Mis', '250 GR', FALSE),
  ('054E', 'Tarsüt Tereyağı 250 Gr', 'Tarsüt', '250 GR', FALSE),
  ('02PB', 'Güneşoğlu Köy Tereyağı 250 Gr', 'Güneşoğlu', '250 GR', FALSE),
  ('0YWX', 'Çokça Acı Biber Salçası 650 Gr', 'Çokça', '650 GR', FALSE),
  ('04ZW', 'Yurdum Tatlı Biber Salçası 650 Gr', 'Yurdum', '650 GR', FALSE),
  ('1OAX', 'Tat Tatlı Biber Salçası Cam 550 Gr', 'Tat', '550 GR', FALSE),
  ('0RIJ', 'Migros Acı Biber Salçası 700 Gr', 'Migros', '700 GR', FALSE),
  ('2BYM', 'Burcu Ev Tipi Tatlı Biber Salçası 600 Gr', 'Burcu', '600 GR', FALSE),
  ('0YSO', 'Bizim Vatan Acı Biber Salçası 650 Gr', 'Bizim Vatan', '650 GR', FALSE),
  ('1ZKZ', 'Tat Domates Salçası 170 Gr', 'Tat', '170 GR', FALSE),
  ('0TO8', 'Migros Domates Salçası 830 Gr', 'Migros', '830 GR', FALSE),
  ('02YV', 'Yurda Domates Salçası 830 Gr', 'Yurda', '830 GR', FALSE),
  ('1I61', 'Tat Domates Salçası 830 Gr', 'Tat', '830 GR', FALSE),
  ('0X7M', 'Bizim Vatan Domates Salçası 830 Gr', 'Bizim Vatan', '830 GR', FALSE),
  ('035J', 'Çokça Domates Salçası 28-30 Brix 830 Gr', 'Çokça', '830 GR', FALSE),
  ('00P7', 'Tarım Kredi Anadolu Domates Salçası 830 Gr', 'Tarım Kredi', '830 GR', FALSE),
  ('0G47', 'Carrefour Yağlı Süt 1 Lt', 'Carrefour', '1 LT', FALSE),
  ('1I5D', 'İçim Light Süt 1 Lt', 'İçim', '1 LT', FALSE),
  ('1H2F', 'Dost %0.5 Yağlı Süt 1 Lt', 'Dost', '1 LT', FALSE),
  ('0PY7', 'Mis Yarım Yağlı Uht Süt 1 Lt', 'Mis', '1 LT', FALSE),
  ('0827', 'Tarım Kredi Yağlı Süt %3.1 1 Lt', 'Tarım Kredi', '1 LT', FALSE),
  ('06EX', 'Göynük Doğal %3.1 Yağlı Süt 1 Lt', 'Göynük', '1 LT', FALSE),
  ('2266', 'İçim Yağlı Süt 1 Lt', 'İçim', '1 LT', FALSE),
  ('1OMF', 'Domates 1 Kg', 'Markasız', '1 KG', TRUE),
  ('0009', 'Domates 1 Kg', 'Markasız', '1 KG', TRUE),
  ('0MB6', 'Yerli Domates 1 Kg', 'Markasız', '1 KG', TRUE),
  ('1NCL', 'Patates 1 Kg', 'Markasız', '1 KG', TRUE),
  ('06O4', 'Patates Taze 1 Kg', 'Markasız', '1 KG', TRUE),
  ('1U5E', 'Havuç 1 Kg', 'Markasız', '1 KG', TRUE),
  ('01T4', 'Havuç Paket 350 Gr', 'Markasız', '350 GR', FALSE),
  ('1ITJ', 'Sivri Biber 1 Kg', 'Markasız', '1 KG', TRUE),
  ('0RWI', 'Keskinoğlu Yumurta 53-62 Gr 6 Adet', 'Keskinoğlu', '6 ADET', FALSE),
  ('07JT', 'Kumbasar Yumurta 53-62 Gr 6 Adet', 'Kumbasar', '6 ADET', FALSE),
  ('0QE9', 'Organik Yumurta 6 Adet', 'Markasız', '6 ADET', FALSE),
  ('0DJX', 'Tarım Kredi Gezen Tavuk Yumurta 10 Adet', 'Tarım Kredi', '10 ADET', FALSE),
  ('21EH', 'Yumurta L Boy 63-72 Gr 15 Adet', 'Markasız', '15 ADET', FALSE),
  ('2CRW', 'Yumtat Yumurta Beyaz L Boy 63-72 Gr 15 Adet', 'Yumtat', '15 ADET', FALSE),
  ('0SJS', 'Güzide Hanım Organik Yumurta 6 Adet', 'Güzide Hanım', '6 ADET', FALSE),
  ('052U', 'Saban Kırmızı Mercimek 1 Kg', 'Saban', '1 KG', FALSE),
  ('0YOC', 'Anadolu Mutfağı Kırmızı Mercimek 1 Kg', 'Anadolu Mutfağı', '1 KG', FALSE),
  ('0343', 'Carrefour Kırmızı Mercimek 1 Kg', 'Carrefour', '1 KG', FALSE),
  ('12QB', 'Migros Yerli Kırmızı Mercimek 1 Kg', 'Migros', '1 KG', FALSE),
  ('0GVV', 'Yöremce Kırmızı Top Tane Mercimek 1 Kg', 'Yöremce', '1 KG', FALSE),
  ('12VP', 'TMO Kırmızı Mercimek 1 Kg', 'TMO', '1 KG', FALSE),
  ('03W7', 'Yurda Kırmızı Mercimek 1 Kg', 'Yurda', '1 KG', FALSE),
  ('0HS1', 'Carrefour Osmancık Pirinç 1 Kg', 'Carrefour', '1 KG', FALSE),
  ('0Z47', 'Ovadan İthal Pilavlık Pirinç 1 Kg', 'Ovadan', '1 KG', FALSE),
  ('00RM', 'Yurda Pilavlık Pirinç 1 Kg', 'Yurda', '1 KG', FALSE),
  ('10D6', 'Anadolu Mutfağı Yerli Pilavlık Pirinç 1 Kg', 'Anadolu Mutfağı', '1 KG', FALSE),
  ('0XG5', 'Migros Osmancık Pirinç 1 Kg', 'Migros', '1 KG', FALSE),
  ('05UZ', 'Efsane Ekonomik Pilavlık Pirinç 1 Kg', 'Efsane', '1 KG', FALSE),
  ('0A7F', 'Tarım Kredi Osmancık Pirinç 1 Kg', 'Tarım Kredi', '1 KG', FALSE),
  ('0F4O', 'Carrefour Arpa Şehriye 500 Gr', 'Carrefour', '500 GR', FALSE),
  ('0VH6', 'Migros Arpa Şehriye 500 Gr', 'Migros', '500 GR', FALSE),
  ('03U5', 'Tarım Kredi Anadolu Arpa Şehriye 500 Gr', 'Tarım Kredi', '500 GR', FALSE),
  ('05LC', 'Cardella Arpa Şehriye 500 Gr', 'Cardella', '500 GR', FALSE),
  ('10AB', 'Bendo Arpa Şehriye Makarna 500 Gr', 'Bendo', '500 GR', FALSE),
  ('107G', 'Piyale Arpa Şehriye 500 Gr', 'Piyale', '500 GR', FALSE),
  ('2A1X', 'Nuh''un Ankara Arpa Şehriye Makarna 500 Gr', 'Nuh''un Ankara', '500 GR', FALSE),
  ('03XY', 'Şenpiliç Lezita Tavuk Göğüs 1 Kg', 'Şenpiliç Lezita', '1 KG', FALSE),
  ('1EOQ', 'Gedik Piliç Parmak Bonfile 1 Kg', 'Gedik Piliç', '1 KG', FALSE),
  ('21DT', 'Lezita Dondurulmuş Piliç Jumbo Fileto 700 Gr', 'Lezita', '700 GR', FALSE),
  ('0HQA', 'Bakpiliç Donuk Küçük Tabak Fileto 1 Kg', 'Bakpiliç', '1 KG', FALSE),
  ('051O', 'Lezita Tabaklı Y. Fileto Bonfile 1 Kg', 'Lezita', '1 KG', FALSE),
  ('1AIV', 'Uzman Kasap Piliç Bonfile 1 Kg', 'Uzman Kasap', '1 KG', FALSE),
  ('07C8', 'Tazem Piliç Bütün Göğüs 1 Kg', 'Tazem', '1 KG', FALSE),
  ('0AIR', 'Kapya Biber 1 Kg', 'Markasız', '1 KG', TRUE),
  ('11Q2', 'Türkşeker Toz Şeker 1 Kg', 'Türkşeker', '1 KG', FALSE),
  ('1PK8', 'Türkşeker Toz Şeker 5 Kg', 'Türkşeker', '5 KG', FALSE),
  ('03XV', 'Albeyaz Toz Şeker 1 Kg', 'Albeyaz', '1 KG', FALSE),
  ('06XU', 'Tarım Kredi Toz Şeker 2 Kg', 'Tarım Kredi', '2 KG', FALSE),
  ('0TQK', 'Migros Toz Şeker 1 Kg', 'Migros', '1 KG', FALSE),
  ('087E', 'Carrefour Toz Şeker 1 Kg', 'Carrefour', '1 KG', FALSE),
  ('06MY', 'Akşeker Toz Şeker 2 Kg', 'Akşeker', '2 KG', FALSE),
  ('0C5U', 'Pakmaya Buğday Nişastası 200 Gr', 'Pakmaya', '200 GR', FALSE),
  ('02IM', 'Öykü Buğday Nişastası 500 Gr', 'Öykü', '500 GR', FALSE),
  ('1ET6', 'Dorbi Buğday Nişastası 200 Gr', 'Dorbi', '200 GR', FALSE),
  ('20HA', 'Dr. Oetker Buğday Nişastası 150 Gr', 'Dr. Oetker', '150 GR', FALSE),
  ('10G0', 'Piyale Buğday Nişastası 200 Gr', 'Piyale', '200 GR', FALSE),
  ('1AOQ', 'Migros Buğday Nişastası 250 Gr', 'Migros', '250 GR', FALSE),
  ('13K6', 'Sanita Buğday Nişastası 200 Gr', 'Sanita', '200 GR', FALSE),
  ('1688', 'Nimet Buğday Unu 2 Kg', 'Nimet', '2 KG', FALSE),
  ('0STQ', 'Piyale Un 2 Kg', 'Piyale', '2 KG', FALSE),
  ('0Y3L', 'Söke Un 1 Kg', 'Söke', '1 KG', FALSE),
  ('0AKI', 'Carrefour Buğday Unu 1 Kg', 'Carrefour', '1 KG', FALSE),
  ('0AC0', 'Akun Çorumlu Un 2 Kg', 'Akun', '2 KG', FALSE),
  ('02HU', 'Tarım Kredi Anadolu Un 2 Kg', 'Tarım Kredi', '2 KG', FALSE),
  ('02VH', 'Efsane Buğday Unu 2 Kg', 'Efsane', '2 KG', FALSE),
  ('10SZ', 'Piyale Instant Maya 3x11 Gr', 'Piyale', '33 GR', FALSE),
  ('21AO', 'Dr. Oetker Kuru Maya 50 Gr', 'Dr. Oetker', '50 GR', FALSE),
  ('1OM3', 'Dr. Oetker Instant Maya 30 Gr', 'Dr. Oetker', '30 GR', FALSE),
  ('11P4', 'Dorbi Instant Kuru Maya 5x11 Gr', 'Dorbi', '55 GR', FALSE),
  ('21VR', 'Pakmaya Kuru Maya 100 Gr', 'Pakmaya', '100 GR', FALSE),
  ('2246', 'Merko Gusdo Rendelenmiş Domates 700 Gr', 'Merko', '700 GR', FALSE),
  ('0A0F', 'Sade Organik Rendelenmiş Domates 345 Gr', 'Sade Organik', '345 GR', FALSE),
  ('1ZBU', 'Burcu Organik Rendelenmiş Domates 685 Gr', 'Burcu', '685 GR', FALSE),
  ('1UZ9', 'Tat Domates Püresi 200 Gr', 'Tat', '200 GR', FALSE),
  ('216F', 'Tukaş Domates Püresi 700 Gr', 'Tukaş', '700 GR', FALSE),
  ('09AF', 'Haktat Kaşar Peyniri 400 Gr', 'Haktat', '400 GR', FALSE),
  ('0DD2', 'Carrefour Kaşar Peyniri 225 Gr', 'Carrefour', '225 GR', FALSE),
  ('10YS', 'Tarabya Kaşar Peyniri 225 Gr', 'Tarabya', '225 GR', FALSE),
  ('0PUF', 'Mis Tam Yağlı Kaşar Peyniri 225 Gr', 'Mis', '225 GR', FALSE),
  ('0LSG', 'Onsüt Tam Yağlı Taze Kaşar Peyniri 225 Gr', 'Onsüt', '225 GR', FALSE),
  ('01N9', 'Binvezir Taze Kaşar 500 Gr', 'Binvezir', '500 GR', FALSE),
  ('0BSH', 'Tarsüt Tam Yağlı Kaşar Peyniri 400 Gr', 'Tarsüt', '400 GR', FALSE),
  ('1YHK', 'President Rende Mozzarella Peyniri 200 Gr', 'President', '200 GR', FALSE),
  ('0VAV', 'Bahçıvan Rende Mozzarella Peyniri 150 Gr', 'Bahçıvan', '150 GR', FALSE),
  ('0ZHO', 'Mis Rende Mozzarella Peyniri 150 Gr', 'Mis', '150 GR', FALSE),
  ('1ZDG', 'Bahçıvan Rende Mozzarella Peyniri 200 Gr', 'Bahçıvan', '200 GR', FALSE),
  ('01W3', 'Emin Dana Dilimli Sucuk 250 Gr', 'Emin', '250 GR', FALSE),
  ('1Z9I', 'Pınar Mangal Keyfi Sucuk 300 Gr', 'Pınar', '300 GR', FALSE),
  ('0OBA', 'Baştacı Dilimli Dana Sucuk 250 Gr', 'Baştacı', '250 GR', FALSE),
  ('1UD3', 'Aytaç Çiftlik Kangal Sucuk Isıl İşlem 250 Gr', 'Aytaç', '250 GR', FALSE),
  ('06VB', 'Namet Dilimli Dana Sucuk 250 Gr', 'Namet', '250 GR', FALSE),
  ('0C7D', 'Tarım Kredi Fermente Dana Kangal Sucuk 180 Gr', 'Tarım Kredi', '180 GR', FALSE),
  ('0QL8', 'Bizim Vatan Mısır Konservesi 400 Gr', 'Bizim Vatan', '400 GR', FALSE),
  ('01R0', 'Yurdum Mısır Konservesi 340 Gr', 'Yurdum', '340 GR', FALSE),
  ('0URH', 'Tukaş Mısır 340 Gr', 'Tukaş', '340 GR', FALSE),
  ('20ZF', 'Tat Mısır 210 Gr', 'Tat', '210 GR', FALSE),
  ('0ZT4', 'Çokça Konserve Mısır 400 Gr', 'Çokça', '400 GR', FALSE),
  ('0UFA', 'Burcu Cam Konserve Mısır 320 Gr', 'Burcu', '320 GR', FALSE),
  ('0TH3', 'Fora Dilimli Yeşil Zeytin 160 Gr', 'Fora', '160 GR', FALSE),
  ('0ILH', 'Fora Dilimli Siyah Zeytin 1 Kg', 'Fora', '1 KG', FALSE),
  ('1I10', 'Ece Dilimli Yeşil Zeytin 130 Gr', 'Ece', '130 GR', FALSE),
  ('0149', 'File Sarımsak 200 Gr', 'Markasız', '200 GR', FALSE),
  ('0IPO', 'Sarımsak File 250 Gr', 'Markasız', '250 GR', FALSE),
  ('04HR', 'Sarımsak 1 Kg', 'Markasız', '1 KG', TRUE),
  ('0S2P', 'Kuru Sarımsak 1 Kg', 'Markasız', '1 KG', TRUE),
  ('0HDH', 'Taşköprü Sarımsak 1 Kg', 'Markasız', '1 KG', TRUE),
  ('1KVM', 'Indomie Special Paket Noodle 75 Gr', 'İndomie', '75 GR', FALSE),
  ('06GC', 'Noodlex Spesiyal Çeşnili Noodle 70 Gr', 'Noodlex', '70 GR', FALSE),
  ('1SPH', 'Indomie Special Noodle 75 Gr', 'İndomie', '75 GR', FALSE),
  ('1IBK', 'Indomie Tavuk Köri Tavuk Noodle 75 Gr', 'İndomie', '75 GR', FALSE),
  ('1YQU', 'Indomie Tavuk Noodle 70 Gr', 'İndomie', '70 GR', FALSE),
  ('2B36', 'Dudomi Köri Tavuklu Noodle 70 Gr', 'Dudomi', '70 GR', FALSE),
  ('1D0O', 'Chefline Glutensiz Soya Sosu 150 Ml', 'Chefline', '150 ML', FALSE),
  ('1DJO', 'Migros Soya Sosu 250 Ml', 'Migros', '250 ML', FALSE),
  ('1DHL', 'Şef Franzi Soya Sosu 250 Ml', 'Şef Franzi', '250 ML', FALSE),
  ('07XF', 'Zencefil 250 Gr', 'Markasız', '250 GR', FALSE),
  ('0NIT', 'Zencefil Paket 200 Gr', 'Markasız', '200 GR', FALSE),
  ('0AQ6', 'Carrefour Selection Zencefil 150 Gr', 'Carrefour', '150 GR', FALSE),
  ('051R', 'Yeşil Soğan Demet 1 Adet', 'Markasız', '1 ADET', FALSE),
  ('0X7I', 'Amoy Susam Yağı 150 Gr', 'Amoy', '150 GR', FALSE),
  ('0FGL', 'Soya Filizi 125 Gr', 'Markasız', '125 GR', FALSE),
  ('082M', 'Kültür Mantarı 400 Gr', 'Markasız', '400 GR', FALSE),
  ('08J2', 'Mantar 300 Gr', 'Markasız', '300 GR', FALSE),
  ('1N66', 'Mantar Paket 400 Gr', 'Markasız', '400 GR', FALSE),
  ('06E4', 'Mantar Tabak 300 Gr', 'Markasız', '300 GR', FALSE),
  ('2A0M', 'Safkar Mantar 400 Gr', 'Safkar', '400 GR', FALSE),
  ('0ULT', 'Müslümoğlu Dana Dilim Kavurma 150 Gr', 'Müslümoğlu', '150 GR', FALSE),
  ('1J8K', 'Sultan Dilimli Kavurma 100 Gr', 'Sultan', '100 GR', FALSE),
  ('05GN', 'Emin Kavurma 150 Gr', 'Emin', '150 GR', FALSE),
  ('0DGV', 'Tarım Kredi Dana Dilimli Donuk Kavurma 250 Gr', 'Tarım Kredi', '250 GR', FALSE),
  ('1RTW', 'Maret Dana Kavurma 100 Gr', 'Maret', '100 GR', FALSE),
  ('10RX', 'Lezzetlim Dana Kavurma 150 Gr', 'Lezzetlim', '150 GR', FALSE),
  ('0UCY', 'Baştacı Dana Kavurma 150 Gr', 'Baştacı', '150 GR', FALSE),
  ('209M', 'Sütaş Yemeklik Krema 200 Ml', 'Sütaş', '200 ML', FALSE),
  ('1QVH', 'İçim Şef %18 Yağlı Krema 200 Ml', 'İçim', '200 ML', FALSE),
  ('0FHZ', 'Carrefour Krema %18 Yağlı 200 Ml', 'Carrefour', '200 ML', FALSE),
  ('2650', 'İçim %18 Yağlı Krema 200 Ml', 'İçim', '200 ML', FALSE),
  ('0F9H', 'Mis Uht Krema %18 Yağlı 200 Ml', 'Mis', '200 ML', FALSE),
  ('02FV', 'Tarım Kredi %18 Yağlı Krema 200 Ml', 'Tarım Kredi', '200 ML', FALSE),
  ('2AML', 'İçim %18 Yağlı Süt Krema 200 Gr', 'İçim', '200 GR', FALSE),
  ('0KAB', 'Kayseri Şeker Kahverengi Şeker 500 Gr', 'Kayseri Şeker', '500 GR', FALSE),
  ('0HE8', 'Carrefour Kahverengi Toz Şeker 500 Gr', 'Carrefour', '500 GR', FALSE),
  ('0ICK', 'Banvit Pirzola 1 Kg', 'Banvit', '1 KG', FALSE),
  ('19KJ', 'Gedik Piliç But Pirzola 1 Kg', 'Gedik', '1 KG', FALSE),
  ('06M5', 'Tazem Piliç Pirzola 1 Kg', 'Tazem', '1 KG', FALSE),
  ('09LN', 'Şenpiliç Tavuk Pirzola 1 Kg', 'Şenpiliç', '1 KG', FALSE),
  ('0HHN', 'Erpiliç Taze Ekonomik Tabak Derili But Pirzola 1 Kg', 'Erpiliç', '1 KG', FALSE),
  ('186C', 'Gedik Piliç But Izgara Tava 1 Kg', 'Gedik Piliç', '1 KG', FALSE),
  ('0GOL', 'Lezita Tabaklı Derisiz But Izgara 1 Kg', 'Lezita', '1 KG', FALSE),
  ('1B82', 'Uzman Kasap Piliç But Izgara 1 Kg', 'Uzman Kasap', '1 KG', FALSE),
  ('184X', 'Keskinoğlu Tavuk But Izgara Tava 1 Kg', 'Keskinoğlu', '1 KG', FALSE),
  ('0PVW', 'Mor Soğan 1 Kg', 'Markasız', '1 KG', TRUE),
  ('102P', 'Kabak 1 Kg', 'Markasız', '1 KG', TRUE),
  ('0B2C', 'Sakız Kabak 1 Kg', 'Markasız', '1 KG', TRUE);

INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru fasulye' AND p.external_id = '3WCC';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru fasulye' AND p.external_id = '1YA7';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru fasulye' AND p.external_id = '034U';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru fasulye' AND p.external_id = '0WV5';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru fasulye' AND p.external_id = '003P';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru fasulye' AND p.external_id = '0BAF';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Soğan' AND p.external_id = '1YYM';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '0I1A';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '0WL0';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '01RG';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '0PB2';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '0ZWJ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '2ACU';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tereyağı' AND p.external_id = '1WSJ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tereyağı' AND p.external_id = '0SZ1';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tereyağı' AND p.external_id = '035D';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tereyağı' AND p.external_id = '054E';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tereyağı' AND p.external_id = '02PB';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Biber salçası' AND p.external_id = '0YWX';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Biber salçası' AND p.external_id = '04ZW';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Biber salçası' AND p.external_id = '1OAX';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Biber salçası' AND p.external_id = '0RIJ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Biber salçası' AND p.external_id = '2BYM';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Biber salçası' AND p.external_id = '0YSO';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates salçası' AND p.external_id = '1ZKZ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates salçası' AND p.external_id = '0TO8';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates salçası' AND p.external_id = '02YV';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates salçası' AND p.external_id = '1I61';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates salçası' AND p.external_id = '0X7M';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates salçası' AND p.external_id = '035J';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates salçası' AND p.external_id = '00P7';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Süt' AND p.external_id = '0G47';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Süt' AND p.external_id = '1I5D';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Süt' AND p.external_id = '1H2F';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Süt' AND p.external_id = '0PY7';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Süt' AND p.external_id = '0827';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Süt' AND p.external_id = '06EX';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Süt' AND p.external_id = '2266';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates' AND p.external_id = '1OMF';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates' AND p.external_id = '0009';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates' AND p.external_id = '0MB6';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Patates' AND p.external_id = '1NCL';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Patates' AND p.external_id = '06O4';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Havuç' AND p.external_id = '1U5E';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Havuç' AND p.external_id = '01T4';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sivri biber' AND p.external_id = '1ITJ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Yumurta' AND p.external_id = '0RWI';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Yumurta' AND p.external_id = '07JT';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Yumurta' AND p.external_id = '0QE9';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Yumurta' AND p.external_id = '0DJX';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Yumurta' AND p.external_id = '21EH';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Yumurta' AND p.external_id = '2CRW';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Yumurta' AND p.external_id = '0SJS';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kırmızı mercimek' AND p.external_id = '052U';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kırmızı mercimek' AND p.external_id = '0YOC';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kırmızı mercimek' AND p.external_id = '0343';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kırmızı mercimek' AND p.external_id = '12QB';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kırmızı mercimek' AND p.external_id = '0GVV';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kırmızı mercimek' AND p.external_id = '12VP';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kırmızı mercimek' AND p.external_id = '03W7';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Pirinç' AND p.external_id = '0HS1';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Pirinç' AND p.external_id = '0Z47';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Pirinç' AND p.external_id = '00RM';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Pirinç' AND p.external_id = '10D6';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Pirinç' AND p.external_id = '0XG5';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Pirinç' AND p.external_id = '05UZ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Pirinç' AND p.external_id = '0A7F';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Arpa şehriye' AND p.external_id = '0F4O';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Arpa şehriye' AND p.external_id = '0VH6';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Arpa şehriye' AND p.external_id = '03U5';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Arpa şehriye' AND p.external_id = '05LC';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Arpa şehriye' AND p.external_id = '10AB';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Arpa şehriye' AND p.external_id = '107G';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Arpa şehriye' AND p.external_id = '2A1X';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk göğsü' AND p.external_id = '03XY';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk göğsü' AND p.external_id = '1EOQ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk göğsü' AND p.external_id = '21DT';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk göğsü' AND p.external_id = '0HQA';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk göğsü' AND p.external_id = '051O';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk göğsü' AND p.external_id = '1AIV';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk göğsü' AND p.external_id = '07C8';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kapya biber' AND p.external_id = '0AIR';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Toz şeker' AND p.external_id = '11Q2';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Toz şeker' AND p.external_id = '1PK8';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Toz şeker' AND p.external_id = '03XV';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Toz şeker' AND p.external_id = '06XU';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Toz şeker' AND p.external_id = '0TQK';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Toz şeker' AND p.external_id = '087E';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Toz şeker' AND p.external_id = '06MY';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Buğday nişastası' AND p.external_id = '0C5U';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Buğday nişastası' AND p.external_id = '02IM';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Buğday nişastası' AND p.external_id = '1ET6';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Buğday nişastası' AND p.external_id = '20HA';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Buğday nişastası' AND p.external_id = '10G0';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Buğday nişastası' AND p.external_id = '1AOQ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Buğday nişastası' AND p.external_id = '13K6';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Un' AND p.external_id = '1688';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Un' AND p.external_id = '0STQ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Un' AND p.external_id = '0Y3L';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Un' AND p.external_id = '0AKI';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Un' AND p.external_id = '0AC0';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Un' AND p.external_id = '02HU';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Un' AND p.external_id = '02VH';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru maya' AND p.external_id = '10SZ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru maya' AND p.external_id = '21AO';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru maya' AND p.external_id = '1OM3';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru maya' AND p.external_id = '11P4';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru maya' AND p.external_id = '21VR';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates sos' AND p.external_id = '2246';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates sos' AND p.external_id = '0A0F';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates sos' AND p.external_id = '1ZBU';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates sos' AND p.external_id = '1UZ9';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Domates sos' AND p.external_id = '216F';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kaşar peyniri' AND p.external_id = '09AF';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kaşar peyniri' AND p.external_id = '0DD2';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kaşar peyniri' AND p.external_id = '10YS';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kaşar peyniri' AND p.external_id = '0PUF';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kaşar peyniri' AND p.external_id = '0LSG';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kaşar peyniri' AND p.external_id = '01N9';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kaşar peyniri' AND p.external_id = '0BSH';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mozzarella' AND p.external_id = '1YHK';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mozzarella' AND p.external_id = '0VAV';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mozzarella' AND p.external_id = '0ZHO';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mozzarella' AND p.external_id = '1ZDG';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sucuk' AND p.external_id = '01W3';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sucuk' AND p.external_id = '1Z9I';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sucuk' AND p.external_id = '0OBA';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sucuk' AND p.external_id = '1UD3';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sucuk' AND p.external_id = '06VB';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sucuk' AND p.external_id = '0C7D';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mısır konservesi' AND p.external_id = '0QL8';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mısır konservesi' AND p.external_id = '01R0';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mısır konservesi' AND p.external_id = '0URH';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mısır konservesi' AND p.external_id = '20ZF';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mısır konservesi' AND p.external_id = '0ZT4';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mısır konservesi' AND p.external_id = '0UFA';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dilimli zeytin' AND p.external_id = '0TH3';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dilimli zeytin' AND p.external_id = '0ILH';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dilimli zeytin' AND p.external_id = '1I10';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sarımsak' AND p.external_id = '0149';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sarımsak' AND p.external_id = '0IPO';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sarımsak' AND p.external_id = '04HR';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sarımsak' AND p.external_id = '0S2P';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Sarımsak' AND p.external_id = '0HDH';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Noodle' AND p.external_id = '1KVM';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Noodle' AND p.external_id = '06GC';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Noodle' AND p.external_id = '1SPH';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Noodle' AND p.external_id = '1IBK';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Noodle' AND p.external_id = '1YQU';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Noodle' AND p.external_id = '2B36';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Soya sosu' AND p.external_id = '1D0O';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Soya sosu' AND p.external_id = '1DJO';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Soya sosu' AND p.external_id = '1DHL';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Zencefil' AND p.external_id = '07XF';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Zencefil' AND p.external_id = '0NIT';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Zencefil' AND p.external_id = '0AQ6';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Taze soğan' AND p.external_id = '051R';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Susam yağı' AND p.external_id = '0X7I';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Soya filizi' AND p.external_id = '0FGL';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kültür mantarı' AND p.external_id = '082M';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kültür mantarı' AND p.external_id = '08J2';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kültür mantarı' AND p.external_id = '1N66';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kültür mantarı' AND p.external_id = '06E4';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kültür mantarı' AND p.external_id = '2A0M';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kavurma' AND p.external_id = '0ULT';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kavurma' AND p.external_id = '1J8K';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kavurma' AND p.external_id = '05GN';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kavurma' AND p.external_id = '0DGV';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kavurma' AND p.external_id = '1RTW';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kavurma' AND p.external_id = '10RX';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kavurma' AND p.external_id = '0UCY';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Krema' AND p.external_id = '209M';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Krema' AND p.external_id = '1QVH';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Krema' AND p.external_id = '0FHZ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Krema' AND p.external_id = '2650';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Krema' AND p.external_id = '0F9H';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Krema' AND p.external_id = '02FV';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Krema' AND p.external_id = '2AML';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Esmer şeker' AND p.external_id = '0KAB';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Esmer şeker' AND p.external_id = '0HE8';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk but' AND p.external_id = '0ICK';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk but' AND p.external_id = '19KJ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk but' AND p.external_id = '06M5';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk but' AND p.external_id = '09LN';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk but' AND p.external_id = '0HHN';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk but' AND p.external_id = '186C';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk but' AND p.external_id = '0GOL';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk but' AND p.external_id = '1B82';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tavuk but' AND p.external_id = '184X';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mor soğan' AND p.external_id = '0PVW';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kabak' AND p.external_id = '102P';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kabak' AND p.external_id = '0B2C';

INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 8990, '89,90 ₺/Kg', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '3WCC' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 8295, '207,37 ₺/Kg', '2026-10-15 08:11:00' FROM product p, store_chain c WHERE p.external_id = '1YA7' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 8900, '89,00 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '034U' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 7150, '178,75 ₺/Kg', '2026-10-15 08:11:00' FROM product p, store_chain c WHERE p.external_id = '1YA7' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 8900, '89,00 ₺/Kg', '2026-10-15 08:08:00' FROM product p, store_chain c WHERE p.external_id = '0WV5' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 8950, '89,50 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '003P' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 11900, '119,00 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '0BAF' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 2990, '29,90 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1YYM' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 2990, '29,90 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1YYM' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 3495, '34,95 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1YYM' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 3500, '35,00 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1YYM' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 26000, '650,00 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '0I1A' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 39900, '997,50 ₺/Kg', '2026-10-15 08:07:00' FROM product p, store_chain c WHERE p.external_id = '0WL0' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 35000, '875,00 ₺/Kg', '2026-10-15 08:12:00' FROM product p, store_chain c WHERE p.external_id = '01RG' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 32500, '1.083,33 ₺/Kg', '2026-10-15 08:10:00' FROM product p, store_chain c WHERE p.external_id = '0PB2' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 29900, '747,50 ₺/Kg', '2026-10-15 08:12:00' FROM product p, store_chain c WHERE p.external_id = '0ZWJ' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimpaşa  Üsküdar', 87500, '875,00 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '2ACU' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 9995, '999,50 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1WSJ' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 9995, '999,50 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1WSJ' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 16300, '652,00 ₺/Kg', '2026-10-15 08:11:00' FROM product p, store_chain c WHERE p.external_id = '0SZ1' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 16300, '652,00 ₺/Kg', '2026-10-15 08:08:00' FROM product p, store_chain c WHERE p.external_id = '035D' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 15500, '620,00 ₺/Kg', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '054E' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 16900, '676,00 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '02PB' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 8950, '137,69 ₺/Kg', '2026-10-15 08:12:00' FROM product p, store_chain c WHERE p.external_id = '0YWX' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 8950, '137,69 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '04ZW' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 9995, '181,73 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1OAX' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 9795, '139,93 ₺/Kg', '2026-10-15 08:10:00' FROM product p, store_chain c WHERE p.external_id = '0RIJ' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 8900, '148,33 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '2BYM' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 7250, '111,54 ₺/Kg', '2026-10-15 08:08:00' FROM product p, store_chain c WHERE p.external_id = '0YSO' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 3995, '235,00 ₺/Kg', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '1ZKZ' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 6895, '83,07 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '0TO8' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 6750, '81,33 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '02YV' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 6900, '83,13 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1I61' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 6750, '81,33 ₺/Kg', '2026-10-15 08:08:00' FROM product p, store_chain c WHERE p.external_id = '0X7M' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 6750, '81,33 ₺/Kg', '2026-10-15 08:12:00' FROM product p, store_chain c WHERE p.external_id = '035J' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 7490, '90,24 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '00P7' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 5275, '52,75 ₺/Lt', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '0G47' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 6490, '64,90 ₺/Lt', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '1I5D' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 3250, '32,50 ₺/Lt', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '1H2F' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 4350, '43,50 ₺/Lt', '2026-10-15 08:08:00' FROM product p, store_chain c WHERE p.external_id = '0PY7' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 5450, '54,50 ₺/Lt', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '0827' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 5250, '52,50 ₺/Lt', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '06EX' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 5950, '59,50 ₺/Lt', '2026-10-15 08:16:00' FROM product p, store_chain c WHERE p.external_id = '2266' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye', 5900, '59,00 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1OMF' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 7995, '79,95 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1OMF' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 5490, '54,90 ₺/Kg', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '0009' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Kadıköy Istanbul', 5590, '55,90 ₺/Kg', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '0009' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 5900, '59,00 ₺/Kg', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '0009' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 6990, '69,90 ₺/Kg', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '0009' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Moda Bademalt', 6990, '69,90 ₺/Kg', '2026-10-15 08:16:00' FROM product p, store_chain c WHERE p.external_id = '0MB6' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Kadıköy Istanbul', 2890, '28,90 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '1NCL' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 2990, '29,90 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '1NCL' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 3500, '35,00 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '1NCL' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 3500, '35,00 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '1NCL' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selamlıüsküdar', 3995, '39,95 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '1NCL' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 2990, '29,90 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '06O4' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 3495, '34,95 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1U5E' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 3900, '39,00 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1U5E' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 4900, '49,00 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1U5E' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Kadıköy Istanbul', 1950, '55,71 ₺/Kg', '2026-10-15 08:10:00' FROM product p, store_chain c WHERE p.external_id = '01T4' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 9995, '99,95 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1ITJ' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 11950, '119,50 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1ITJ' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 12900, '129,00 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1ITJ' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 13990, '139,90 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1ITJ' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 14995, '149,95 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1ITJ' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 5650, '9,42 ₺/Adet', '2026-10-15 08:10:00' FROM product p, store_chain c WHERE p.external_id = '0RWI' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 4595, '7,66 ₺/Adet', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '07JT' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 7500, '12,50 ₺/Adet', '2026-10-15 08:12:00' FROM product p, store_chain c WHERE p.external_id = '0QE9' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Kızıltoprak', 8500, '8,50 ₺/Adet', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '0DJX' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 9900, '6,60 ₺/Adet', '2026-10-15 08:12:00' FROM product p, store_chain c WHERE p.external_id = '21EH' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 7900, '5,27 ₺/Adet', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '2CRW' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye', 7500, '12,50 ₺/Adet', '2026-10-15 08:08:00' FROM product p, store_chain c WHERE p.external_id = '0SJS' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 4950, '49,50 ₺/Kg', '2026-10-15 08:12:00' FROM product p, store_chain c WHERE p.external_id = '052U' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 4950, '49,50 ₺/Kg', '2026-10-15 08:08:00' FROM product p, store_chain c WHERE p.external_id = '0YOC' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 4995, '49,95 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '0343' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 7400, '74,00 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '12QB' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 4950, '49,50 ₺/Kg', '2026-10-15 08:11:00' FROM product p, store_chain c WHERE p.external_id = '0GVV' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 4600, '46,00 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '12VP' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 4950, '49,50 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '03W7' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 8095, '80,95 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '0HS1' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 5750, '57,50 ₺/Kg', '2026-10-15 08:11:00' FROM product p, store_chain c WHERE p.external_id = '0Z47' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 5750, '57,50 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '00RM' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 6450, '64,50 ₺/Kg', '2026-10-15 08:08:00' FROM product p, store_chain c WHERE p.external_id = '10D6' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 8095, '80,95 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '0XG5' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 5750, '57,50 ₺/Kg', '2026-10-15 08:12:00' FROM product p, store_chain c WHERE p.external_id = '05UZ' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 9450, '94,50 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '0A7F' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 1795, '35,90 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '0F4O' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 1795, '35,90 ₺/Kg', '2026-10-15 08:10:00' FROM product p, store_chain c WHERE p.external_id = '0VH6' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 1800, '36,00 ₺/Kg', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '03U5' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 1500, '30,00 ₺/Kg', '2026-10-15 08:12:00' FROM product p, store_chain c WHERE p.external_id = '05LC' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 1700, '34,00 ₺/Kg', '2026-10-15 08:11:00' FROM product p, store_chain c WHERE p.external_id = '10AB' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 1700, '34,00 ₺/Kg', '2026-10-15 08:08:00' FROM product p, store_chain c WHERE p.external_id = '107G' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 3650, '73,00 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '2A1X' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 18900, '189,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '03XY' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 27900, '279,00 ₺/Kg', '2026-10-16 08:21:00' FROM product p, store_chain c WHERE p.external_id = '1EOQ' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 16950, '242,14 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '21DT' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 25900, '259,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0HQA' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 24590, '245,90 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '051O' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Üsküdar Paşakapısı', 29995, '299,95 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '1AIV' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 19900, '199,00 ₺/Kg', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '07C8' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 11990, '119,90 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0AIR' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 12900, '129,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0AIR' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 5700, '57,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '11Q2' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 21900, '43,80 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1PK8' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 5250, '52,50 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '03XV' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 10200, '51,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '06XU' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 5295, '52,95 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0TQK' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 5295, '52,95 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '087E' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 9900, '49,50 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '06MY' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 5050, '252,50 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0C5U' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 4450, '89,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '02IM' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 2250, '112,50 ₺/Kg', '2026-10-16 08:25:00' FROM product p, store_chain c WHERE p.external_id = '1ET6' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 3825, '255,00 ₺/Kg', '2026-10-16 08:29:00' FROM product p, store_chain c WHERE p.external_id = '20HA' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 2050, '102,50 ₺/Kg', '2026-10-16 08:21:00' FROM product p, store_chain c WHERE p.external_id = '10G0' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 3095, '123,80 ₺/Kg', '2026-10-16 08:23:00' FROM product p, store_chain c WHERE p.external_id = '1AOQ' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 1725, '86,25 ₺/Kg', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '13K6' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 6000, '30,00 ₺/Kg', '2026-10-16 08:25:00' FROM product p, store_chain c WHERE p.external_id = '1688' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 6000, '30,00 ₺/Kg', '2026-10-16 08:22:00' FROM product p, store_chain c WHERE p.external_id = '0STQ' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 3297, '32,97 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0Y3L' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 3500, '35,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0AKI' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 6000, '30,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0AC0' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 6000, '30,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '02HU' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 6000, '30,00 ₺/Kg', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '02VH' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 1200, '363,64 ₺/Kg', '2026-10-16 08:21:00' FROM product p, store_chain c WHERE p.external_id = '10SZ' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 3950, '790,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '21AO' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 3345, '1.115,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1OM3' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 2000, '363,64 ₺/Kg', '2026-10-16 08:25:00' FROM product p, store_chain c WHERE p.external_id = '11P4' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 3250, '1.083,33 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1OM3' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 5975, '597,50 ₺/Kg', '2026-10-16 08:29:00' FROM product p, store_chain c WHERE p.external_id = '21VR' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 3200, '45,71 ₺/Kg', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '2246' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 18690, '541,74 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0A0F' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 9995, '145,91 ₺/Kg', '2026-10-16 08:23:00' FROM product p, store_chain c WHERE p.external_id = '1ZBU' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 3095, '154,75 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1UZ9' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 4150, '59,29 ₺/Kg', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '216F' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 2321, '116,05 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1UZ9' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 2995, '149,75 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1UZ9' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 18900, '472,50 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '09AF' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 12990, '577,33 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0DD2' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 11500, '511,11 ₺/Kg', '2026-10-16 08:25:00' FROM product p, store_chain c WHERE p.external_id = '10YS' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 11500, '511,11 ₺/Kg', '2026-10-16 08:21:00' FROM product p, store_chain c WHERE p.external_id = '0PUF' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 11750, '522,22 ₺/Kg', '2026-10-16 08:23:00' FROM product p, store_chain c WHERE p.external_id = '0LSG' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 23900, '478,00 ₺/Kg', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '01N9' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 20400, '510,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0BSH' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 17495, '874,75 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '1YHK' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 12750, '850,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0VAV' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 10500, '700,00 ₺/Kg', '2026-10-16 08:21:00' FROM product p, store_chain c WHERE p.external_id = '0ZHO' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 22995, '1.149,75 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '1ZDG' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 20900, '836,00 ₺/Kg', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '01W3' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Moda Caddesı Mını', 27500, '916,67 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '1Z9I' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 31500, '1.050,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '1Z9I' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kostak Ümraniye', 20900, '836,00 ₺/Kg', '2026-10-16 08:25:00' FROM product p, store_chain c WHERE p.external_id = '0OBA' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye', 18900, '756,00 ₺/Kg', '2026-10-16 08:21:00' FROM product p, store_chain c WHERE p.external_id = '1UD3' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 20900, '836,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '06VB' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 22900, '1.272,22 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0C7D' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 5300, '132,50 ₺/Kg', '2026-10-16 08:21:00' FROM product p, store_chain c WHERE p.external_id = '0QL8' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 5300, '155,88 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '01R0' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 4995, '146,91 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0URH' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 5800, '170,59 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0URH' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Moda Cad', 3746, '178,38 ₺/Kg', '2026-10-16 08:29:00' FROM product p, store_chain c WHERE p.external_id = '20ZF' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 5300, '132,50 ₺/Kg', '2026-10-16 08:24:00' FROM product p, store_chain c WHERE p.external_id = '0ZT4' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 5900, '184,38 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0UFA' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Caferağa M Migros', 12500, '781,25 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0TH3' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 34000, '340,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0ILH' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 7500, '576,92 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1I10' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Kadıköy Istanbul', 3990, '199,50 ₺/Kg', '2026-10-16 08:24:00' FROM product p, store_chain c WHERE p.external_id = '0149' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 5490, '219,60 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0IPO' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 13900, '139,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '04HR' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 19500, '195,00 ₺/Adet', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0S2P' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 7990, '79,90 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0HDH' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 19995, '199,95 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0HDH' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 1975, '263,33 ₺/Kg', '2026-10-16 08:25:00' FROM product p, store_chain c WHERE p.external_id = '1KVM' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 1550, '221,43 ₺/Kg', '2026-10-16 08:21:00' FROM product p, store_chain c WHERE p.external_id = '06GC' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 1496, '199,47 ₺/Kg', '2026-10-16 08:23:00' FROM product p, store_chain c WHERE p.external_id = '1SPH' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 1975, '263,33 ₺/Kg', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '1IBK' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 1995, '285,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1YQU' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 1975, '282,14 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1YQU' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 1850, '264,29 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '2B36' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 6590, '439,33 ₺/Lt', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1D0O' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 7595, '303,80 ₺/Lt', '2026-10-16 08:23:00' FROM product p, store_chain c WHERE p.external_id = '1DJO' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 7590, '303,60 ₺/Lt', '2026-10-16 08:22:00' FROM product p, store_chain c WHERE p.external_id = '1DHL' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 8900, '356,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '07XF' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Kadıköy Istanbul', 4950, '247,50 ₺/Kg', '2026-10-16 08:24:00' FROM product p, store_chain c WHERE p.external_id = '0NIT' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 8550, '570,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0AQ6' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selamlıüsküdar', 2995, '29,95 ₺/Adet', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '051R' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 34290, '2.286,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0X7I' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 21990, '1.759,20 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0FGL' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 6900, '172,50 ₺/Kg', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '082M' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye', 7490, '249,67 ₺/Kg', '2026-10-16 08:29:00' FROM product p, store_chain c WHERE p.external_id = '08J2' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 8490, '212,25 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1N66' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 5590, '186,33 ₺/Kg', '2026-10-16 08:25:00' FROM product p, store_chain c WHERE p.external_id = '06E4' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 8995, '224,87 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '2A0M' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 26500, '1.766,67 ₺/Kg', '2026-10-16 08:23:00' FROM product p, store_chain c WHERE p.external_id = '0ULT' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 17995, '1.799,50 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '1J8K' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 24900, '1.660,00 ₺/Kg', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '05GN' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 36900, '1.476,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '0DGV' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 16500, '1.650,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1RTW' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 24900, '1.660,00 ₺/Kg', '2026-10-16 08:22:00' FROM product p, store_chain c WHERE p.external_id = '10RX' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 24900, '1.660,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0UCY' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Doğanevler Ümraniye Istanbul', 6450, '322,50 ₺/Lt', '2026-10-16 08:29:00' FROM product p, store_chain c WHERE p.external_id = '209M' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 6590, '329,50 ₺/Lt', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '1QVH' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 5500, '275,00 ₺/Lt', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0FHZ' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 4750, '237,50 ₺/Lt', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '2650' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 5500, '275,00 ₺/Lt', '2026-10-16 08:21:00' FROM product p, store_chain c WHERE p.external_id = '0F9H' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Market', 5600, '280,00 ₺/Lt', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '02FV' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 5750, '287,50 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '2AML' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 4995, '99,90 ₺/Kg', '2026-10-16 08:23:00' FROM product p, store_chain c WHERE p.external_id = '0KAB' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 6995, '139,90 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0HE8' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Moda Caddesı Mını', 14990, '149,90 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0ICK' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 24900, '249,00 ₺/Kg', '2026-10-16 08:21:00' FROM product p, store_chain c WHERE p.external_id = '19KJ' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 24900, '249,00 ₺/Kg', '2026-10-16 08:26:00' FROM product p, store_chain c WHERE p.external_id = '06M5' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 24900, '249,00 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '09LN' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Kızıltoprak', 24900, '249,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0HHN' AND c.code = 'tarim_kredi';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 35900, '359,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '186C' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 23990, '239,90 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0GOL' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Üsküdar Paşakapısı', 35995, '359,95 ₺/Kg', '2026-10-16 08:23:00' FROM product p, store_chain c WHERE p.external_id = '1B82' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 35900, '359,00 ₺/Kg', '2026-10-16 08:25:00' FROM product p, store_chain c WHERE p.external_id = '184X' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 3995, '39,95 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0PVW' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 4950, '49,50 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0PVW' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 4990, '49,90 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0PVW' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Kadıköy Istanbul', 5290, '52,90 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '102P' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 5995, '59,95 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '102P' AND c.code = 'hakmar';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Moda Caddesı Mını', 5990, '59,90 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0B2C' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 6995, '69,95 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0B2C' AND c.code = 'migros';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('etli-kuru-fasulye', 'Etli kuru fasulye', 80, 6, CONCAT_WS(CHAR(10 USING utf8mb4), 'Fasulyeyi bir gece önceden suda beklet.', 'Suyunu süz, fasulyeyi yıka. Yeni suda haşla, suyunu at.', 'Eti ayrı tencerede haşla. Suyunu sakla, eti ayır.', 'Tereyağı ile sıvı yağı ısıt, doğranmış soğanı kavur.', 'Haşlanmış eti ekle, kısaca kavur.', 'Salçayı ekle, kokusu çıkana kadar kavur. Fasulyeyi ekle, karıştır.', 'Tuz, kimyon ve karabiberi ekle. Sıcak su ya da sakladığın et suyuyla üstünü kapat.', 'Kısık ateşte fasulye yumuşayana kadar pişir.'), 'yemek.com', 'https://www.yemek.com/tarif/etli-kuru-fasulye/', 'etli-kuru-fasulye.jpg', 'E4024', 'CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Kuru_fasulye_from_Turkey.jpg');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 2, 'su bardağı', 380 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Kuru fasulye';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 2, 'adet orta boy', 240 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Soğan';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 300, 'g', 300 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Dana kuşbaşı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 1, 'yemek kaşığı', 15 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Tereyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 2, 'yemek kaşığı', 30 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Biber salçası';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 2, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Sıvı yağ';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Kimyon';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Karabiber';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('etsiz-kuru-fasulye', 'Etsiz kuru fasulye', 120, 6, CONCAT_WS(CHAR(10 USING utf8mb4), 'Fasulyeyi bir gece önceden su ve sütle buzdolabında beklet.', 'Suyunu süz, fasulyeyi yavaşça yıka.', 'Fasulyeyi tuzlu suda haşla, köpüğünü al. Birkaç tane tadıp piştiğini kontrol et, süz.', 'Soğanı ince doğra. Tereyağı ve zeytinyağında yumuşat.', 'Toz kırmızı biberi ve salçayı ekle. Su ya da et suyunu ve tuzu ekle, kısa süre kaynat.', 'Fasulyeyi ve kuru biberleri sosa ekle. Kaşıkla karıştırma, tencereyi salla.', 'Sos koyulaşıp üstte yağ toplanana kadar kısık ateşte yaklaşık 20 dakika pişir.', 'Mümkünse bir gece dinlendir. Isıtırken kaşıkla karıştırma.'), 'yemek.com', 'https://yemek.com/tarif/etsiz-kuru-fasulye/', 'etsiz-kuru-fasulye.jpg', 'Miansari66', 'CC0', 'https://commons.wikimedia.org/wiki/File:Kuru_Fasulye...JPG');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 2, 'su bardağı', 380 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Kuru fasulye';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 1, 'su bardağı', 200 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Süt';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 5, 'yemek kaşığı', 75 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Tereyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 2, 'adet orta boy', 240 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Soğan';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 1, 'yemek kaşığı', 15 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Domates salçası';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 4, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Zeytinyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 4, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Toz kırmızı biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 3, 'adet', 0 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Kuru kırmızı biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 10, 2.5, 'su bardağı', 0 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Su';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('mercimek-corbasi', 'Mercimek çorbası', 60, 6, CONCAT_WS(CHAR(10 USING utf8mb4), 'Derin tencerede sıvı yağı ısıt. Doğranmış soğanı yumuşayana kadar kavur.', 'Unu ekle, kokusu çıkıp renk alana kadar kavur. Havucu ve patatesi ekle, karıştır.', 'Yıkayıp süzdüğün mercimeği, tuzu ve karabiberi ekle. İyice karıştır.', 'Et suyu tabletiyle hazırladığın sıcak suyu ekle.', 'Kapağı kapalı, ara ara karıştırarak yaklaşık 40 dakika pişir. Sebzeler iyice yumuşamalı.', 'El blenderıyla pürüzsüz olana kadar çek. 5 dakika daha kaynat, ocaktan al.', 'Küçük tavada sıvı yağı ve tereyağını ısıt. Pul biberi ekle, 2 dakika sonra ocaktan al.', 'Çorbayı kaselere koy, üstüne biberli yağı gezdir. Sıcak servis et.'), 'yemek.com', 'https://yemek.com/tarif/mercimek-corbasi/', 'mercimek-corbasi.jpg', 'Onthewings', 'CC0', 'https://commons.wikimedia.org/wiki/File:Homemade_Lentil_Soup_-_Lavash_2025-02-10.jpg');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 1.5, 'su bardağı', 255.0 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Kırmızı mercimek';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 1, 'adet büyük', 200 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Soğan';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 1, 'adet', 80 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Havuç';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 1, 'adet büyük', 250 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Patates';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 2, 'yemek kaşığı', 30 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Tereyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 6, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Sıvı yağ';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Un';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Karabiber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 10, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Pul biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 11, 1, 'adet', 0 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Et suyu tableti';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 12, 6, 'su bardağı', 0 FROM recipe r, ingredient i WHERE r.slug = 'mercimek-corbasi' AND i.name = 'Su';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('menemen', 'Menemen', 40, 4, CONCAT_WS(CHAR(10 USING utf8mb4), 'Geniş tavada zeytinyağını ve tereyağını ısıt.', 'Doğradığın sivri biberleri ekle, kavur.', 'Rendelediğin domatesleri biberlerin üstüne ekle.', 'Tuz, karabiber ve pul biberi ekle. Domatesin suyu azalana kadar pişir.', 'Suyu biraz çekilince yumurta aklarını ekle, sürekli karıştır.', 'Aklar pişince sarıları ekle. 1 dakika karıştır, ocaktan al.', 'İstersen doğranmış maydanoz serp. Sıcak servis et.'), 'yemek.com', 'https://yemek.com/tarif/menemen/', 'menemen.jpg', 'E4024', 'CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Sahanda_menemen_in_Ankara.jpg');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 3, 'adet orta boy', 450 FROM recipe r, ingredient i WHERE r.slug = 'menemen' AND i.name = 'Domates';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 4, 'adet', 80 FROM recipe r, ingredient i WHERE r.slug = 'menemen' AND i.name = 'Sivri biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 3, 'adet', 3 FROM recipe r, ingredient i WHERE r.slug = 'menemen' AND i.name = 'Yumurta';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 2, 'yemek kaşığı', 30 FROM recipe r, ingredient i WHERE r.slug = 'menemen' AND i.name = 'Tereyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 2, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'menemen' AND i.name = 'Zeytinyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'menemen' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 0.5, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'menemen' AND i.name = 'Karabiber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 0.5, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'menemen' AND i.name = 'Pul biber';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('sehriyeli-pirinc-pilavi', 'Şehriyeli pirinç pilavı', 30, 4, CONCAT_WS(CHAR(10 USING utf8mb4), 'Pirinci sıcak suyla kapla, yaklaşık 15 dakika beklet. Nişastası çıksın.', 'Bu sırada tencerede sıvı yağı ve tereyağını erit. Şehriyeyi ekle, orta-kısık ateşte kavur.', 'Pirincin suyunu süz. Pirinci tencereye al, kavurmaya devam et.', 'Sıcak suyu ve limon suyunu ekle, pişir.', 'Ocaktan al. Kapağı kapalı 10 dakika demlendir.'), 'yemek.com', 'https://yemek.com/tarif/sehriyeli-pirinc-pilavi/', 'sehriyeli-pirinc-pilavi.jpg', 'E4024', 'CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Turkish_pilav.jpg');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 2, 'su bardağı', 320 FROM recipe r, ingredient i WHERE r.slug = 'sehriyeli-pirinc-pilavi' AND i.name = 'Pirinç';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 1, 'kahve fincanı', 55 FROM recipe r, ingredient i WHERE r.slug = 'sehriyeli-pirinc-pilavi' AND i.name = 'Arpa şehriye';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 2, 'yemek kaşığı', 30 FROM recipe r, ingredient i WHERE r.slug = 'sehriyeli-pirinc-pilavi' AND i.name = 'Tereyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sehriyeli-pirinc-pilavi' AND i.name = 'Sıvı yağ';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 2, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sehriyeli-pirinc-pilavi' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 3, 'damla', 0 FROM recipe r, ingredient i WHERE r.slug = 'sehriyeli-pirinc-pilavi' AND i.name = 'Limon suyu';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 2.5, 'su bardağı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sehriyeli-pirinc-pilavi' AND i.name = 'Su';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('tavuk-sote', 'Tavuk sote', 30, 4, CONCAT_WS(CHAR(10 USING utf8mb4), 'Geniş bir tavayı orta-yüksek ateşte ısıt, 1 kaşık zeytinyağı ekle.', 'Küçük doğradığın tavuğu hafif kızarana kadar sotele, tabağa al. Tava kalabalıksa iki seferde yap.', 'Kalan zeytinyağını ekle. Dilimlenmiş mantarı, doğranmış sarımsağı ve soğanı sotele.', 'Kapya ve sivri biberi ekle, birkaç dakika sotele. Salçaları ekle, karıştır.', 'Doğranmış domatesi, tavuğu, toz kırmızı biberi, tuzu, kekiği, karabiberi ve suyu ekle, karıştır.', 'Kapağı kapat. Orta ateşte 10 dakika, tavuk iyice pişene kadar pişir.'), 'cookingorgeous.com', 'https://cookingorgeous.com/blog/tavuk-sote-turkish-chicken-saute/', 'tavuk-sote.jpg', 'Samet', '', '');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 700, 'g', 700 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Tavuk göğsü';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 200, 'g', 200 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Kültür mantarı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 3, 'diş', 15 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Sarımsak';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 1, 'adet orta boy', 120 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Soğan';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 100, 'g', 100 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Kapya biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 100, 'g', 100 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Sivri biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 250, 'g', 250 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Domates';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Domates salçası';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Biber salçası';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 10, 2, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Zeytinyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 11, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Toz kırmızı biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 12, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 13, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Kekik';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 14, 0.5, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Karabiber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 15, 50, 'ml', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuk-sote' AND i.name = 'Su';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('firin-sutlac', 'Fırın sütlaç', 100, 10, CONCAT_WS(CHAR(10 USING utf8mb4), '2 litre sütü ve pirinci derin bir tencereye al.', 'Kaynayınca ateşi kısık-orta ayara al.', 'Ara ara karıştırarak 1-1,5 saat pişir. Süt azalsın, pirinç tam pişsin. Dibini tutturma, taşırma.', 'Nişastayı 2 kaşık sütle pürüzsüz olana kadar karıştır. Tencereye ekle, sürekli karıştırarak 2-3 dakika pişir.', 'Şekeri, tuzu ve kremayı ekle. Sürekli karıştırarak 5 dakika pişir. Hafif koyulaşsın ama akışkan kalsın. Ocağı kapat.', 'Fırına dayanıklı kaselere paylaştır. Her kaseden önce tencereyi karıştır, pirinç eşit dağılsın.', 'Fırını yalnız üst ızgara ayarına getir.', 'Kaseleri derin bir tepsiye diz. Kaselerin yarısına kadar kaynar su dök. Tepsiyi orta rafa koy, üstleri kızarana kadar pişir.', 'Oda sıcaklığına gelince buzdolabında soğut. İstersen üstüne dövülmüş fındık ya da tarçın serp.'), 'chocolatesandchai.com', 'https://www.chocolatesandchai.com/sutlac-turkish-rice-pudding-recipe/', 'firin-sutlac.jpg', 'Samet', '', '');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 2, 'litre', 2030 FROM recipe r, ingredient i WHERE r.slug = 'firin-sutlac' AND i.name = 'Süt';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 75, 'g', 75 FROM recipe r, ingredient i WHERE r.slug = 'firin-sutlac' AND i.name = 'Pirinç';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 25, 'g', 25 FROM recipe r, ingredient i WHERE r.slug = 'firin-sutlac' AND i.name = 'Buğday nişastası';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 200, 'g', 200 FROM recipe r, ingredient i WHERE r.slug = 'firin-sutlac' AND i.name = 'Toz şeker';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 120, 'ml', 120 FROM recipe r, ingredient i WHERE r.slug = 'firin-sutlac' AND i.name = 'Krema';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 1, 'tutam', 0 FROM recipe r, ingredient i WHERE r.slug = 'firin-sutlac' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'firin-sutlac' AND i.name = 'Tarçın';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('zencefilli-soya-soslu-tavuk', 'Zencefilli soya soslu tavuk', 60, 8, CONCAT_WS(CHAR(10 USING utf8mb4), 'Sarımsağı ince doğra, zencefili rendele. Küçük bir kasede esmer şekeri, soya sosunu, sarımsağı, zencefili, karabiberi ve 1 kaşık sıvı yağı karıştır.', 'Tavukları geniş bir kaba ya da kilitli poşete koy. Sosu üstüne dök, her yeri kaplansın. En az 30 dakika, en çok 1 gün buzdolabında beklet.', 'Geniş bir tavayı orta ateşte ısıt. Yarım kaşık sıvı yağ ekle, tavaya yay.', 'Tavukların yarısını iki yüzü iyice kızarıp içi pişene kadar pişir. Temiz bir tabağa al, kalanını da pişir.', 'Kalan sosu tavaya dök. Dipteki kızarmış parçaları çırparak kaynat. Koyu bir sos olana kadar kaynat.', 'Ocağı kapat. Tavukları tavaya geri koy, sosa bula. İstersen doğranmış taze soğan ve susam serp.'), 'budgetbytes.com', 'https://www.budgetbytes.com/sticky-ginger-soy-glazed-chicken/', 'zencefilli-soya-soslu-tavuk.jpg', 'Samet', '', '');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 8, 'adet kemiksiz', 800 FROM recipe r, ingredient i WHERE r.slug = 'zencefilli-soya-soslu-tavuk' AND i.name = 'Tavuk but';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 4, 'yemek kaşığı', 55 FROM recipe r, ingredient i WHERE r.slug = 'zencefilli-soya-soslu-tavuk' AND i.name = 'Esmer şeker';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 3, 'yemek kaşığı', 45 FROM recipe r, ingredient i WHERE r.slug = 'zencefilli-soya-soslu-tavuk' AND i.name = 'Soya sosu';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 2, 'diş', 10 FROM recipe r, ingredient i WHERE r.slug = 'zencefilli-soya-soslu-tavuk' AND i.name = 'Sarımsak';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 1, 'yemek kaşığı', 10 FROM recipe r, ingredient i WHERE r.slug = 'zencefilli-soya-soslu-tavuk' AND i.name = 'Zencefil';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 2, 'dal', 0 FROM recipe r, ingredient i WHERE r.slug = 'zencefilli-soya-soslu-tavuk' AND i.name = 'Taze soğan';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 1.5, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'zencefilli-soya-soslu-tavuk' AND i.name = 'Sıvı yağ';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'zencefilli-soya-soslu-tavuk' AND i.name = 'Karabiber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'zencefilli-soya-soslu-tavuk' AND i.name = 'Susam';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('kavurmali-pizza', 'Kavurmalı pizza', 60, 4, CONCAT_WS(CHAR(10 USING utf8mb4), 'Unu geniş bir kaba al. Ortasını aç, mayayı koy. Şekeri ve tuzu ekle.', 'Ilık suyun hepsini ekle.', 'Zeytinyağını ekle, malzemeler birleşene kadar yoğur.', 'Kabın üstünü streç filmle ört. Oda sıcaklığında yaklaşık 30 dakika, hacmi iki katına çıkana kadar dinlendir.', 'Hamuru biraz yoğurup havasını al, ikiye böl. Bu hamurdan 2 pizza çıkar.', 'Hamuru pişirme kâğıdı serili tepsiye al. Elinle ortadan kenarlara doğru yuvarlak aç. İstersen oklava kullan.', 'Salçayı, açacak kadar suyu ve kekiği bir kasede karıştır. Sosu hamurun her yerine sür, rendelenmiş kaşarı serp.', 'Küp doğranmış domatesi, kavurmayı ve biberi diz. 180 derecede ısıtılmış fırında altı ve üstü kızarana kadar pişir.', 'Sıcak servis et. İstersen üstüne biraz zeytinyağı gezdir.'), 'yemek.com', 'https://yemek.com/tarif/kavurmali-pizza/', 'kavurmali-pizza.jpg', 'Samet', '', '');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 5, 'su bardağı', 600 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Un';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 0.5, 'paket', 5.0 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Kuru maya';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 200, 'g', 200 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Kavurma';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 150, 'g', 150 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Kaşar peyniri';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 1, 'adet orta boy', 150 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Domates';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 1, 'adet', 20 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Sivri biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Domates salçası';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Toz şeker';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 4, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Zeytinyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 10, 2, 'su bardağı', 0 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Su';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 11, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 12, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'kavurmali-pizza' AND i.name = 'Kekik';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('sucuklu-pizza', 'Sucuklu pizza', 52, 4, CONCAT_WS(CHAR(10 USING utf8mb4), 'Ilık suyu, şekeri ve mayayı bir kapta karıştır.', 'Zeytinyağının 3 kaşığını, unu ve tuzu ekleyip yoğur. Hamur toplanmazsa unu azar azar ekle. Hamur çok sert olmasın.', 'Üstünü kapat, 30 dakika mayalandır.', 'Bu sırada rendelenmiş domatesi, sarımsağı, bir tutam tuzu ve kalan zeytinyağını tencerede pişir, soğumaya bırak. Sucuğu ince dilimle, kaşarı rendele.', 'Mayalanan hamuru ikiye böl. Unlu tezgâhta yuvarlak aç, kenarlarını içe kıvır.', 'Sosu hamurun üstüne sür.', 'Kaşarı eşit serp, sucuk dilimlerini diz.', 'En yüksek ayara (220-250 derece) ısıtılmış fırında yaklaşık 10 dakika pişir. Dilimleyip servis et.'), 'yemek.com', 'https://yemek.com/tarif/sucuklu-pizza/', 'sucuklu-pizza.jpg', 'Samet', '', '');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 3, 'su bardağı', 360 FROM recipe r, ingredient i WHERE r.slug = 'sucuklu-pizza' AND i.name = 'Un';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 1, 'tatlı kaşığı', 3 FROM recipe r, ingredient i WHERE r.slug = 'sucuklu-pizza' AND i.name = 'Kuru maya';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 200, 'g', 200 FROM recipe r, ingredient i WHERE r.slug = 'sucuklu-pizza' AND i.name = 'Sucuk';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 250, 'g', 250 FROM recipe r, ingredient i WHERE r.slug = 'sucuklu-pizza' AND i.name = 'Kaşar peyniri';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 2, 'adet büyük boy', 400 FROM recipe r, ingredient i WHERE r.slug = 'sucuklu-pizza' AND i.name = 'Domates';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 2, 'diş', 10 FROM recipe r, ingredient i WHERE r.slug = 'sucuklu-pizza' AND i.name = 'Sarımsak';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sucuklu-pizza' AND i.name = 'Toz şeker';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 4, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sucuklu-pizza' AND i.name = 'Zeytinyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 1.5, 'su bardağı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sucuklu-pizza' AND i.name = 'Su';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 10, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sucuklu-pizza' AND i.name = 'Tuz';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('tavuklu-pizza', 'Tavuklu pizza', 45, 4, CONCAT_WS(CHAR(10 USING utf8mb4), 'Unu, mayayı ve tuzu yoğurma kabında karıştır. Ilık suyu ve 1 kaşık zeytinyağını ekle. Ele yapışmayan yumuşak bir hamur olana kadar yoğur. Üstünü ört, ılık yerde 30-40 dakika mayalandır.', 'Tavuk göğsünü jülyen ya da küp doğra, tavuk baharatıyla karıştır. Sıvı yağda suyunu salıp çekene kadar sotele.', 'Domates sosunu, kalan zeytinyağını, fesleğeni, pul biberi, toz kırmızı biberi, karabiberi ve tuzu bir kasede karıştır.', 'Mor soğanı ince doğra, biberleri ince dilimle. Mısırın suyunu süz.', 'Mayalanan hamuru elinle ya da merdaneyle pizza şeklinde aç. Pişirme kâğıdı serili tepsiye al.', 'Sosu hamura eşit yay.', 'Tavuğu, soğanı, biberleri ve mısırı sosun üstüne dağıt.', 'En üste bol rendelenmiş mozzarella serp.', '200 derecede ısıtılmış fırında kenarları ve üstü kızarana kadar, yaklaşık 15-20 dakika pişir.'), 'yemek.com', 'https://yemek.com/tarif/tavuklu-pizza/', 'tavuklu-pizza.jpg', 'Samet', '', '');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 300, 'g', 300 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Un';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 2, 'çay kaşığı', 4 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Kuru maya';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 2, 'dilim', 300 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Tavuk göğsü';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 250, 'ml', 250 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Domates sos';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 1, 'kase', 100 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Mozzarella';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 1, 'adet küçük boy', 80 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Mor soğan';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 1, 'adet', 150 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Kapya biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 1, 'adet', 20 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Sivri biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 1, 'kutu', 340 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Mısır konservesi';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 10, 2, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Zeytinyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 11, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Sıvı yağ';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 12, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Tavuk baharatı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 13, 1, 'su bardağı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Su';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 14, 2, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Fesleğen';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 15, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Pul biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 16, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Toz kırmızı biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 17, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Karabiber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 18, 2, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'tavuklu-pizza' AND i.name = 'Tuz';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('sebzeli-pizza', 'Sebzeli pizza', 40, 4, CONCAT_WS(CHAR(10 USING utf8mb4), 'Sütü, suyu, mayayı ve şekeri yoğurma kabında karıştır, maya erisin.', 'Unu ve tuzu ekleyip yoğur. Unu azar azar ekle. Elini yağlayarak hamuru topla.', 'Orta yumuşaklıkta bir hamur olsun. Üstünü ört, 30-40 dakika mayalandır.', 'Rendelenmiş domatesi, sarımsağı ve zeytinyağını tavaya al, pişir.', 'Salçayı, bir küp şekeri, sirkeyi, baharatları ve bir tutam tuzu ekle. 5 dakika daha pişir, soğumaya bırak.', 'Mayalanan hamuru yeniden yoğur. Unlu tezgâhta 2 eşit parçaya böl, top yap.', 'Elinle ya da oklavayla yuvarlak aç. Yağlamadan doğrudan fırın tepsisine al.', 'Hamur tepsiye tutunup biraz kabarsın, sonra sosu yay.', 'Önce biraz kaşar serp. Dilimlenmiş mantarı, kabağı, biberi, mısırı ve halka doğranmış mor soğanı diz. Susam serp.', '200 derecede, alt-üst ısıtmada 10-15 dakika pişir. Kalan kaşarı serp.', '2-3 dakika daha pişir, sıcak servis et.'), 'yemek.com', 'https://yemek.com/tarif/sebzeli-pizza/', 'sebzeli-pizza.jpg', 'Samet', '', '');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 3, 'su bardağı', 360 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Un';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 0.5, 'su bardağı', 100.0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Süt';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 0.5, 'paket', 5.0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Kuru maya';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 2, 'su bardağı', 200 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Kaşar peyniri';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 1, 'kase', 100 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Kültür mantarı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 1, 'adet', 200 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Kabak';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 2, 'adet', 40 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Sivri biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 4, 'yemek kaşığı', 60 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Mısır konservesi';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 1, 'adet orta boy', 120 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Mor soğan';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 10, 1, 'adet orta boy', 150 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Domates';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 11, 1, 'diş', 5 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Sarımsak';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 12, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Domates salçası';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 13, 1, 'tatlı kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Toz şeker';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 14, 1, 'su bardağı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Su';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 15, 3, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Sıvı yağ';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 16, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Zeytinyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 17, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 18, 2, 'damla', 0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Sirke';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 19, 1, 'tutam', 0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Toz kırmızı biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 20, 1, 'tutam', 0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Fesleğen';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 21, 1, 'tutam', 0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Kekik';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 22, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'sebzeli-pizza' AND i.name = 'Susam';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('ramen', 'Ramen', 45, 2, CONCAT_WS(CHAR(10 USING utf8mb4), 'Tavuğu üstünü örtecek kadar suyla tencerede haşla. Zencefili, tuzu, sarımsağı ve taze soğanın yarısını ekle.', 'Pişen tavuğu çıkar, didikle. Kalan suyu süz.', 'Süzdüğün suya soya sosunu ve susam yağını ekle, yeniden kaynat.', 'Yumurtaları kaynar suda 6-7 dakika haşla.', 'Ayrı tencerede suya kabartma tozunu ekle. Erişteyi paketteki süreye göre pişir (genelde 4-5 dakika).', 'Derin kaseye önce erişteyi koy. Üstüne tavuğu, ikiye böldüğün yumurtayı, taze soğanın yeşil kısmını ve soya filizini diz.', 'Sıcak çorba suyunu gezdir. İstersen biraz daha susam yağı ya da acı sos ekle.'), 'yemek.com', 'https://yemek.com/tarif/ramen/', 'ramen.jpg', 'Samet', '', '');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 400, 'g', 400 FROM recipe r, ingredient i WHERE r.slug = 'ramen' AND i.name = 'Tavuk göğsü';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 1, 'paket', 70 FROM recipe r, ingredient i WHERE r.slug = 'ramen' AND i.name = 'Noodle';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 2, 'adet', 2 FROM recipe r, ingredient i WHERE r.slug = 'ramen' AND i.name = 'Yumurta';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 8, 'dal', 1.0 FROM recipe r, ingredient i WHERE r.slug = 'ramen' AND i.name = 'Taze soğan';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 100, 'g', 100 FROM recipe r, ingredient i WHERE r.slug = 'ramen' AND i.name = 'Soya filizi';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 2, 'yemek kaşığı', 30 FROM recipe r, ingredient i WHERE r.slug = 'ramen' AND i.name = 'Soya sosu';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 1, 'yemek kaşığı', 15 FROM recipe r, ingredient i WHERE r.slug = 'ramen' AND i.name = 'Susam yağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 1, 'tatlı kaşığı', 5 FROM recipe r, ingredient i WHERE r.slug = 'ramen' AND i.name = 'Zencefil';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 2, 'diş', 10 FROM recipe r, ingredient i WHERE r.slug = 'ramen' AND i.name = 'Sarımsak';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 10, 0.5, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'ramen' AND i.name = 'Kabartma tozu';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 11, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'ramen' AND i.name = 'Tuz';

