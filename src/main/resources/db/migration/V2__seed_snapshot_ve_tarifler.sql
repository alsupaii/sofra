-- Üretildi: tools/make_seed.py. Kaynak: data/snapshot/2026-10-15-picks.json (marketfiyati.org.tr, 2026-10-15T20:29:42).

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
  ('Sıvı yağ', TRUE),
  ('Zeytinyağı', TRUE),
  ('Tuz', TRUE),
  ('Kimyon', TRUE),
  ('Karabiber', TRUE),
  ('Toz kırmızı biber', TRUE),
  ('Kuru kırmızı biber', TRUE),
  ('Su', TRUE);

INSERT INTO product (external_id, title, brand, pack_label) VALUES
  ('3WCC', 'Kuru Fasulye 1 Kg', 'Markasız', '1 KG'),
  ('1YA7', 'Yurt Kuru Fasulye 400 Gr', 'Yurt', '400 GR'),
  ('034U', 'Saban Kuru Fasulye 1 Kg', 'Saban', '1 KG'),
  ('0WV5', 'Anadolu Mutfağı Kuru Fasulye 1 Kg', 'Anadolu Mutfağı', '1 KG'),
  ('0A83', 'Rençber Dermason Fasulye 1 Kg', 'Rençber', '1 KG'),
  ('1YYM', 'Kuru Soğan Dökme 1 Kg', 'Markasız', '1 KG'),
  ('0I1A', 'Donuk Dana Kuşbaşı 400 Gr', 'Tarım Kredi', '400 GR'),
  ('0WL0', 'Lezzetlim Dana Kuşbaşı 400 Gr', 'Lezzetlim', '400 GR'),
  ('01RG', 'Emin Dana Kuşbaşı Et 400 Gr', 'Emin', '400 GR'),
  ('0PB2', 'Uzman Kasap Dana Kuşbaşı 300 Gr', 'Uzman Kasap', '300 GR'),
  ('0ZWJ', 'Kombinet Dana Kuşbaşı 400 Gr', 'Kombinet', '400 GR'),
  ('2ACU', 'Haket Yemeklik Dana Kuşbaşı 1 Kg', 'Haket', '1 KG'),
  ('1TFP', 'Pınar Tereyağı 125 Gr', 'Pınar', '125 GR'),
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
  ('1T9S', 'İçim Süt 1 Lt', 'İçim', '1 LT'),
  ('1H2F', 'Dost %0.5 Yağlı Süt 1 Lt', 'Dost', '1 LT');

INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru fasulye' AND p.external_id = '3WCC';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru fasulye' AND p.external_id = '1YA7';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru fasulye' AND p.external_id = '034U';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru fasulye' AND p.external_id = '0WV5';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kuru fasulye' AND p.external_id = '0A83';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Soğan' AND p.external_id = '1YYM';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '0I1A';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '0WL0';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '01RG';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '0PB2';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '0ZWJ';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Dana kuşbaşı' AND p.external_id = '2ACU';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Tereyağı' AND p.external_id = '1TFP';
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
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Süt' AND p.external_id = '1T9S';
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Süt' AND p.external_id = '1H2F';

INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 8990, '89,90 ₺/Kg', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '3WCC' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Kadıköy Çarşı M Migros', 8295, '207,37 ₺/Kg', '2026-10-15 08:11:00' FROM product p, store_chain c WHERE p.external_id = '1YA7' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 8900, '89,00 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '034U' AND c.code = 'bim';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Şahap Gürler Kadıköy Istanbul', 7150, '178,75 ₺/Kg', '2026-10-15 08:11:00' FROM product p, store_chain c WHERE p.external_id = '1YA7' AND c.code = 'a101';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Rıhtım Cdkadıköy', 8900, '89,00 ₺/Kg', '2026-10-15 08:08:00' FROM product p, store_chain c WHERE p.external_id = '0WV5' AND c.code = 'sok';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Valide  Üsküdar', 9950, '99,50 ₺/Kg', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '0A83' AND c.code = 'hakmar';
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
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 13690, '1.095,20 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1TFP' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Kadıköy Moda Bademalt', 13795, '1.103,60 ₺/Kg', '2026-10-15 08:15:00' FROM product p, store_chain c WHERE p.external_id = '1TFP' AND c.code = 'carrefour';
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
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 6595, '65,95 ₺/Lt', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '1T9S' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Mjet Kadıköy Rasımpaşa Istanbu', 6950, '69,50 ₺/Lt', '2026-10-15 08:14:00' FROM product p, store_chain c WHERE p.external_id = '1T9S' AND c.code = 'migros';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Selimiye  Üsküdar', 3250, '32,50 ₺/Lt', '2026-10-15 08:13:00' FROM product p, store_chain c WHERE p.external_id = '1H2F' AND c.code = 'bim';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('etli-kuru-fasulye', 'Etli kuru fasulye', 80, 6, CONCAT_WS(CHAR(10 USING utf8mb4), 'Fasulyeyi bir gece önceden suda beklet.', 'Suyunu süz, fasulyeyi yıka. Yeni suda haşla, suyunu at.', 'Eti ayrı tencerede haşla. Suyunu sakla, eti ayır.', 'Tereyağı ile sıvı yağı ısıt, doğranmış soğanı kavur.', 'Haşlanmış eti ekle, kısaca kavur.', 'Salçayı ekle, kokusu çıkana kadar kavur. Fasulyeyi ekle, karıştır.', 'Tuz, kimyon ve karabiberi ekle. Sıcak su ya da sakladığın et suyuyla üstünü kapat.', 'Kısık ateşte fasulye yumuşayana kadar pişir.'), 'yemek.com', 'https://www.yemek.com/tarif/etli-kuru-fasulye/', 'etli-kuru-fasulye.jpg', 'E4024', 'CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Etli_kuru_fasulye.jpg');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 1, '2 su bardağı', '2 su bardağı kullanılır', 1 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Kuru fasulye';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 2, '2 adet orta boy', '2 adet kullanılır', 1 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Soğan';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 3, '300 g', '300 g kullanılır', 1 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Dana kuşbaşı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 4, '1 yemek kaşığı', '1 yemek kaşığı kullanılır', 1 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Tereyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 5, '2 yemek kaşığı', '2 yemek kaşığı kullanılır', 1 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Biber salçası';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 6, '2 yemek kaşığı', '', 1 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Sıvı yağ';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 7, '1 çay kaşığı', '', 1 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 8, '1 çay kaşığı', '', 1 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Kimyon';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 9, '1 çay kaşığı', '', 1 FROM recipe r, ingredient i WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Karabiber';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('etsiz-kuru-fasulye', 'Etsiz kuru fasulye', 120, 6, CONCAT_WS(CHAR(10 USING utf8mb4), 'Fasulyeyi bir gece önceden su ve sütle buzdolabında beklet.', 'Suyunu süz, fasulyeyi yavaşça yıka.', 'Fasulyeyi tuzlu suda haşla, köpüğünü al. Birkaç tane tadıp piştiğini kontrol et, süz.', 'Soğanı ince doğra. Tereyağı ve zeytinyağında yumuşat.', 'Toz kırmızı biberi ve salçayı ekle. Su ya da et suyunu ve tuzu ekle, kısa süre kaynat.', 'Fasulyeyi ve kuru biberleri sosa ekle. Kaşıkla karıştırma, tencereyi salla.', 'Sos koyulaşıp üstte yağ toplanana kadar kısık ateşte yaklaşık 20 dakika pişir.', 'Mümkünse bir gece dinlendir. Isıtırken kaşıkla karıştırma.'), 'yemek.com', 'https://yemek.com/tarif/etsiz-kuru-fasulye/', 'etsiz-kuru-fasulye.jpg', 'E4024', 'CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Kuru_fasulye_(etsiz).jpg');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 1, '2 su bardağı', '2 su bardağı kullanılır', 1 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Kuru fasulye';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 2, '1 su bardağı', '1 su bardağı kullanılır', 1 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Süt';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 3, '5 yemek kaşığı', '5 yemek kaşığı kullanılır', 1 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Tereyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 4, '2 adet orta boy', '2 adet kullanılır', 1 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Soğan';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 5, '1 yemek kaşığı', '1 yemek kaşığı kullanılır', 1 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Domates salçası';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 6, '4 yemek kaşığı', '', 1 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Zeytinyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 7, '1 yemek kaşığı ve 1 çay kaşığı', '', 1 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 8, '1 tatlı kaşığı', '', 1 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Toz kırmızı biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 9, '3 adet', '', 1 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Kuru kırmızı biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) SELECT r.id, i.id, 10, '2,5 su bardağı (ya da et suyu)', '', 1 FROM recipe r, ingredient i WHERE r.slug = 'etsiz-kuru-fasulye' AND i.name = 'Su';

