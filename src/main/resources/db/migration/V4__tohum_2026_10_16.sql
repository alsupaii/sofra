-- Üretildi: tools/make_seed.py. Kaynak: data/snapshot/2026-10-16-picks.json (marketfiyati.org.tr, 2026-10-16T00:25:02).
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
  ('Sıvı yağ', TRUE),
  ('Zeytinyağı', TRUE),
  ('Tuz', TRUE),
  ('Kimyon', TRUE),
  ('Karabiber', TRUE),
  ('Toz kırmızı biber', TRUE),
  ('Kuru kırmızı biber', TRUE),
  ('Su', TRUE),
  ('Un', TRUE),
  ('Pul biber', TRUE),
  ('Et suyu tableti', TRUE),
  ('Limon suyu', TRUE);

INSERT INTO product (external_id, title, brand, pack_label) VALUES
  ('3WCC', 'Kuru Fasulye 1 Kg', 'Markasız', '1 KG'),
  ('1YA7', 'Yurt Kuru Fasulye 400 Gr', 'Yurt', '400 GR'),
  ('034U', 'Saban Kuru Fasulye 1 Kg', 'Saban', '1 KG'),
  ('0WV5', 'Anadolu Mutfağı Kuru Fasulye 1 Kg', 'Anadolu Mutfağı', '1 KG'),
  ('003P', 'Rençber Sıra Fasulye 1 Kg', 'Rençber', '1 KG'),
  ('0BAF', 'Tarım Kredi Fasulye 8 Mm 1 Kg', 'Tarım Kredi', '1 KG'),
  ('1YYM', 'Kuru Soğan Dökme 1 Kg', 'Markasız', '1 KG'),
  ('0I1A', 'Donuk Dana Kuşbaşı 400 Gr', 'Tarım Kredi', '400 GR'),
  ('0WL0', 'Lezzetlim Dana Kuşbaşı 400 Gr', 'Lezzetlim', '400 GR'),
  ('01RG', 'Emin Dana Kuşbaşı Et 400 Gr', 'Emin', '400 GR'),
  ('0PB2', 'Uzman Kasap Dana Kuşbaşı 300 Gr', 'Uzman Kasap', '300 GR'),
  ('0ZWJ', 'Kombinet Dana Kuşbaşı 400 Gr', 'Kombinet', '400 GR'),
  ('2ACU', 'Haket Yemeklik Dana Kuşbaşı 1 Kg', 'Haket', '1 KG'),
  ('1WSJ', 'Sek Tereyağı 100 Gr', 'Sek', '100 GR'),
  ('0SZ1', 'Milkten Tereyağı 250 Gr', 'Milkten', '250 GR'),
  ('035D', 'Mis Tereyağı 250 Gr', 'Mis', '250 GR'),
  ('054E', 'Tarsüt Tereyağı 250 Gr', 'Tarsüt', '250 GR'),
  ('02PB', 'Güneşoğlu Köy Tereyağı 250 Gr', 'Güneşoğlu', '250 GR'),
  ('0YWX', 'Çokça Acı Biber Salçası 650 Gr', 'Çokça', '650 GR'),
  ('04ZW', 'Yurdum Tatlı Biber Salçası 650 Gr', 'Yurdum', '650 GR'),
  ('1OAX', 'Tat Tatlı Biber Salçası Cam 550 Gr', 'Tat', '550 GR'),
  ('0RIJ', 'Migros Acı Biber Salçası 700 Gr', 'Migros', '700 GR'),
  ('2BYM', 'Burcu Ev Tipi Tatlı Biber Salçası 600 Gr', 'Burcu', '600 GR'),
  ('0YSO', 'Bizim Vatan Acı Biber Salçası 650 Gr', 'Bizim Vatan', '650 GR'),
  ('1ZKZ', 'Tat Domates Salçası 170 Gr', 'Tat', '170 GR'),
  ('0TO8', 'Migros Domates Salçası 830 Gr', 'Migros', '830 GR'),
  ('02YV', 'Yurda Domates Salçası 830 Gr', 'Yurda', '830 GR'),
  ('1I61', 'Tat Domates Salçası 830 Gr', 'Tat', '830 GR'),
  ('0X7M', 'Bizim Vatan Domates Salçası 830 Gr', 'Bizim Vatan', '830 GR'),
  ('035J', 'Çokça Domates Salçası 28-30 Brix 830 Gr', 'Çokça', '830 GR'),
  ('00P7', 'Tarım Kredi Anadolu Domates Salçası 830 Gr', 'Tarım Kredi', '830 GR'),
  ('0G47', 'Carrefour Yağlı Süt 1 Lt', 'Carrefour', '1 LT'),
  ('1I5D', 'İçim Light Süt 1 Lt', 'İçim', '1 LT'),
  ('1H2F', 'Dost %0.5 Yağlı Süt 1 Lt', 'Dost', '1 LT'),
  ('0PY7', 'Mis Yarım Yağlı Uht Süt 1 Lt', 'Mis', '1 LT'),
  ('0827', 'Tarım Kredi Yağlı Süt %3.1 1 Lt', 'Tarım Kredi', '1 LT'),
  ('06EX', 'Göynük Doğal %3.1 Yağlı Süt 1 Lt', 'Göynük', '1 LT'),
  ('2266', 'İçim Yağlı Süt 1 Lt', 'İçim', '1 LT'),
  ('1OMF', 'Domates 1 Kg', 'Markasız', '1 KG'),
  ('0009', 'Domates 1 Kg', 'Markasız', '1 KG'),
  ('0MB6', 'Yerli Domates 1 Kg', 'Markasız', '1 KG'),
  ('1NCL', 'Patates 1 Kg', 'Markasız', '1 KG'),
  ('06O4', 'Patates Taze 1 Kg', 'Markasız', '1 KG'),
  ('1U5E', 'Havuç 1 Kg', 'Markasız', '1 KG'),
  ('01T4', 'Havuç Paket 350 Gr', 'Markasız', '350 GR'),
  ('1ITJ', 'Sivri Biber 1 Kg', 'Markasız', '1 KG'),
  ('0RWI', 'Keskinoğlu Yumurta 53-62 Gr 6 Adet', 'Keskinoğlu', '6 ADET'),
  ('07JT', 'Kumbasar Yumurta 53-62 Gr 6 Adet', 'Kumbasar', '6 ADET'),
  ('0QE9', 'Organik Yumurta 6 Adet', 'Markasız', '6 ADET'),
  ('0DJX', 'Tarım Kredi Gezen Tavuk Yumurta 10 Adet', 'Tarım Kredi', '10 ADET'),
  ('21EH', 'Yumurta L Boy 63-72 Gr 15 Adet', 'Markasız', '15 ADET'),
  ('2CRW', 'Yumtat Yumurta Beyaz L Boy 63-72 Gr 15 Adet', 'Yumtat', '15 ADET'),
  ('0SJS', 'Güzide Hanım Organik Yumurta 6 Adet', 'Güzide Hanım', '6 ADET'),
  ('052U', 'Saban Kırmızı Mercimek 1 Kg', 'Saban', '1 KG'),
  ('0YOC', 'Anadolu Mutfağı Kırmızı Mercimek 1 Kg', 'Anadolu Mutfağı', '1 KG'),
  ('0343', 'Carrefour Kırmızı Mercimek 1 Kg', 'Carrefour', '1 KG'),
  ('12QB', 'Migros Yerli Kırmızı Mercimek 1 Kg', 'Migros', '1 KG'),
  ('0GVV', 'Yöremce Kırmızı Top Tane Mercimek 1 Kg', 'Yöremce', '1 KG'),
  ('12VP', 'TMO Kırmızı Mercimek 1 Kg', 'TMO', '1 KG'),
  ('03W7', 'Yurda Kırmızı Mercimek 1 Kg', 'Yurda', '1 KG'),
  ('0HS1', 'Carrefour Osmancık Pirinç 1 Kg', 'Carrefour', '1 KG'),
  ('0Z47', 'Ovadan İthal Pilavlık Pirinç 1 Kg', 'Ovadan', '1 KG'),
  ('00RM', 'Yurda Pilavlık Pirinç 1 Kg', 'Yurda', '1 KG'),
  ('10D6', 'Anadolu Mutfağı Yerli Pilavlık Pirinç 1 Kg', 'Anadolu Mutfağı', '1 KG'),
  ('0XG5', 'Migros Osmancık Pirinç 1 Kg', 'Migros', '1 KG'),
  ('05UZ', 'Efsane Ekonomik Pilavlık Pirinç 1 Kg', 'Efsane', '1 KG'),
  ('0A7F', 'Tarım Kredi Osmancık Pirinç 1 Kg', 'Tarım Kredi', '1 KG'),
  ('0F4O', 'Carrefour Arpa Şehriye 500 Gr', 'Carrefour', '500 GR'),
  ('0VH6', 'Migros Arpa Şehriye 500 Gr', 'Migros', '500 GR'),
  ('03U5', 'Tarım Kredi Anadolu Arpa Şehriye 500 Gr', 'Tarım Kredi', '500 GR'),
  ('05LC', 'Cardella Arpa Şehriye 500 Gr', 'Cardella', '500 GR'),
  ('10AB', 'Bendo Arpa Şehriye Makarna 500 Gr', 'Bendo', '500 GR'),
  ('107G', 'Piyale Arpa Şehriye 500 Gr', 'Piyale', '500 GR'),
  ('2A1X', 'Nuh''un Ankara Arpa Şehriye Makarna 500 Gr', 'Nuh''un Ankara', '500 GR');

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

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('etsiz-kuru-fasulye', 'Etsiz kuru fasulye', 120, 6, CONCAT_WS(CHAR(10 USING utf8mb4), 'Fasulyeyi bir gece önceden su ve sütle buzdolabında beklet.', 'Suyunu süz, fasulyeyi yavaşça yıka.', 'Fasulyeyi tuzlu suda haşla, köpüğünü al. Birkaç tane tadıp piştiğini kontrol et, süz.', 'Soğanı ince doğra. Tereyağı ve zeytinyağında yumuşat.', 'Toz kırmızı biberi ve salçayı ekle. Su ya da et suyunu ve tuzu ekle, kısa süre kaynat.', 'Fasulyeyi ve kuru biberleri sosa ekle. Kaşıkla karıştırma, tencereyi salla.', 'Sos koyulaşıp üstte yağ toplanana kadar kısık ateşte yaklaşık 20 dakika pişir.', 'Mümkünse bir gece dinlendir. Isıtırken kaşıkla karıştırma.'), 'yemek.com', 'https://yemek.com/tarif/etsiz-kuru-fasulye/', 'etsiz-kuru-fasulye.jpg', 'Miansari66', 'CC0', 'https://commons.wikimedia.org/wiki/File:Kuru_Fasulye.JPG');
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

