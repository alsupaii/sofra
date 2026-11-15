-- Üretildi: tools/make_v11.py. Kaynak: data/snapshot/2026-10-16-4-sporcu.json (marketfiyati.org.tr, 2026-10-16T21:20:51).
-- Samet 16.10 (4. tur): sporcu tarifleri ve tanıtımdaki "ne olsun?" sorusu için tarif etiketleri.
-- Yalnız ekleme: V10'dan sonra siparişler tarif ve ürüne bağlı.

CREATE TABLE recipe_tag (
  recipe_id BIGINT NOT NULL,
  tag       ENUM('doyurucu', 'saglikli', 'sporcu', 'tatli') NOT NULL,
  PRIMARY KEY (recipe_id, tag),
  INDEX idx_recipe_tag_tag (tag),
  CONSTRAINT fk_tag_recipe FOREIGN KEY (recipe_id) REFERENCES recipe (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO ingredient (name, is_staple) VALUES
  ('Bulgur', FALSE),
  ('Yoğurt', FALSE),
  ('Yulaf ezmesi', FALSE),
  ('Muz', FALSE),
  ('Keten tohumu', FALSE),
  ('Chia tohumu', FALSE),
  ('Fıstık ezmesi', FALSE),
  ('Kakao', FALSE),
  ('Bal', FALSE),
  ('Köri', TRUE);

INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('1PHS', 'Tat Pilavlık Bulgur 1 Kg', 'Tat', '1 KG', FALSE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Bulgur' AND p.external_id = '1PHS';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 2990, '29,90 ₺/Kg', '2026-10-16 08:29:00' FROM product p, store_chain c WHERE p.external_id = '1PHS' AND c.code = 'carrefour';
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('1ZIU', 'Pınar Yoğurt 150 Gr', 'Pınar', '150 GR', FALSE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Yoğurt' AND p.external_id = '1ZIU';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 3295, '219,67 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1ZIU' AND c.code = 'carrefour';
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('1WBM', 'Eti Lifalif İnce Öğütülmüş Yulaf Ezmesi 350 Gr', 'Eti', '350 GR', FALSE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Yulaf ezmesi' AND p.external_id = '1WBM';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Moda Caddesı Mını', 8000, '228,57 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '1WBM' AND c.code = 'carrefour';
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('1Y3Q', 'Yerli Muz 1 Kg', 'Markasız', '1 KG', TRUE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Muz' AND p.external_id = '1Y3Q';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 9900, '99,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '1Y3Q' AND c.code = 'carrefour';
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('009U', 'Reis Royal Keten Tohumu 500 Gr', 'Reis', '500 GR', FALSE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Keten tohumu' AND p.external_id = '009U';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 12595, '251,90 ₺/Kg', '2026-10-16 08:27:00' FROM product p, store_chain c WHERE p.external_id = '009U' AND c.code = 'carrefour';
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('1YWY', 'Duru Chia Tohumu 80 Gr', 'Duru', '80 GR', FALSE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Chia tohumu' AND p.external_id = '1YWY';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 3995, '499,38 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '1YWY' AND c.code = 'carrefour';
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('210O', 'Züber %100 Fıstık Ezmesi 315 Gr', 'Züber', '315 GR', FALSE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Fıstık ezmesi' AND p.external_id = '210O';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Moda Caddesı Mını', 27995, '888,73 ₺/Kg', '2026-10-16 08:29:00' FROM product p, store_chain c WHERE p.external_id = '210O' AND c.code = 'carrefour';
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('0D88', 'Carrefour Kakao 100 Gr', 'Carrefour', '100 GR', FALSE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Kakao' AND p.external_id = '0D88';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 5790, '579,00 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0D88' AND c.code = 'carrefour';
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('0AVF', 'Carrefour Çiçek Balı 460 Gr', 'Carrefour', '460 GR', FALSE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Bal' AND p.external_id = '0AVF';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 20350, '442,39 ₺/Kg', '2026-10-16 08:28:00' FROM product p, store_chain c WHERE p.external_id = '0AVF' AND c.code = 'carrefour';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('bulgurlu-tavuk', 'Bulgurlu tavuk', 40, 1, CONCAT_WS(CHAR(10 USING utf8mb4), 'Tavuğu küp doğra. Yoğurt, zeytinyağı, tuz, karabiber ve toz biberle karıştır.', 'Kabı kapat, buzdolabında 15-20 dakika beklet. Vaktin yoksa bu adımı atla.', 'Soğanı ince doğra. Küçük bir tencerede sıvı yağda yumuşat.', 'Salçayı ve bulguru ekle, 2-3 dakika kavur.', '2 su bardağı su ekle. Kapağı kapat, bulgur suyu çekene kadar pişir.', 'Ocağı kapat. Bulgur kapağı kapalı demlensin.', 'Tavuğu kızgın tavada, içi pişene kadar sotele.', 'Bulguru tabağa al, tavuğu üstüne koy.'), 'yemek.com', 'https://yemek.com/tarif/bulgurlu-tavuk/', 'bulgurlu-tavuk.jpg', 'E4024', 'CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Tavuk_ve_bulgur_pilav%C4%B1.jpg');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 150, 'g', 150 FROM recipe r, ingredient i WHERE r.slug = 'bulgurlu-tavuk' AND i.name = 'Tavuk göğsü';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 1, 'yemek kaşığı', 15 FROM recipe r, ingredient i WHERE r.slug = 'bulgurlu-tavuk' AND i.name = 'Yoğurt';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 1, 'çay bardağı', 80 FROM recipe r, ingredient i WHERE r.slug = 'bulgurlu-tavuk' AND i.name = 'Bulgur';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 0.5, 'adet orta boy', 60 FROM recipe r, ingredient i WHERE r.slug = 'bulgurlu-tavuk' AND i.name = 'Soğan';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 1, 'tatlı kaşığı', 5 FROM recipe r, ingredient i WHERE r.slug = 'bulgurlu-tavuk' AND i.name = 'Domates salçası';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 2, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'bulgurlu-tavuk' AND i.name = 'Zeytinyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 2, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'bulgurlu-tavuk' AND i.name = 'Sıvı yağ';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'bulgurlu-tavuk' AND i.name = 'Toz kırmızı biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 2, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'bulgurlu-tavuk' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 10, 2, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'bulgurlu-tavuk' AND i.name = 'Karabiber';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('protein-dolu-puding', 'Protein dolu puding', 10, 4, CONCAT_WS(CHAR(10 USING utf8mb4), 'Muzu soy, dilimle.', 'Muzu, keten tohumunu, chia tohumunu, fıstık ezmesini, kakaoyu ve sütü robota koy.', 'Pürüzsüz olana kadar çek.', 'Karışımı kaselere paylaştır.', 'Üstüne yoğurt ve bal ekle, hemen servis et.'), 'yemek.com', 'https://yemek.com/tarif/protein-dolu-puding/', 'protein-dolu-puding.jpg', 'Annapowell', 'CC BY-SA 4.0', 'https://commons.wikimedia.org/wiki/File:Chocolate_Green_Smoothie_Bowl.jpg');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 1, 'adet büyük boy', 200 FROM recipe r, ingredient i WHERE r.slug = 'protein-dolu-puding' AND i.name = 'Muz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 60, 'g', 60 FROM recipe r, ingredient i WHERE r.slug = 'protein-dolu-puding' AND i.name = 'Keten tohumu';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 50, 'g', 50 FROM recipe r, ingredient i WHERE r.slug = 'protein-dolu-puding' AND i.name = 'Chia tohumu';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 2, 'yemek kaşığı', 30 FROM recipe r, ingredient i WHERE r.slug = 'protein-dolu-puding' AND i.name = 'Fıstık ezmesi';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 25, 'g', 25 FROM recipe r, ingredient i WHERE r.slug = 'protein-dolu-puding' AND i.name = 'Kakao';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 2, 'su bardağı', 400 FROM recipe r, ingredient i WHERE r.slug = 'protein-dolu-puding' AND i.name = 'Süt';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 1, 'yemek kaşığı', 15 FROM recipe r, ingredient i WHERE r.slug = 'protein-dolu-puding' AND i.name = 'Yoğurt';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 1, 'tatlı kaşığı', 7 FROM recipe r, ingredient i WHERE r.slug = 'protein-dolu-puding' AND i.name = 'Bal';

INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, photo_file, photo_author, photo_license, photo_source_url) VALUES ('fit-nugget', 'Fit nugget', 45, 2, CONCAT_WS(CHAR(10 USING utf8mb4), 'Fırını 200 °C''ye ısıt. Tavuğu ince şeritler halinde kes.', 'Üç kase hazırla. Birincide yumurtayı zeytinyağıyla çırp.', 'İkincide yulafı bir tutam pul biberle karıştır. Üçüncüde unu tuz ve baharatlarla karıştır.', 'Her şeridi önce una, sonra yumurtaya, en son yulafa bula.', 'Şeritleri yağlı kâğıt serili tepsiye diz.', 'Yaklaşık 25 dakika, üstü kızarana kadar pişir.'), 'yemek.com', 'https://yemek.com/tarif/fit-nugget/', 'fit-nugget.jpg', 'K1234567890y', 'CC0', 'https://commons.wikimedia.org/wiki/File:Some_chicken_nuggets.jpg');
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 1, 'adet', 250 FROM recipe r, ingredient i WHERE r.slug = 'fit-nugget' AND i.name = 'Tavuk göğsü';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 1, 'adet', 1 FROM recipe r, ingredient i WHERE r.slug = 'fit-nugget' AND i.name = 'Yumurta';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 1, 'kase', 80 FROM recipe r, ingredient i WHERE r.slug = 'fit-nugget' AND i.name = 'Yulaf ezmesi';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'fit-nugget' AND i.name = 'Un';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 1, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'fit-nugget' AND i.name = 'Zeytinyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 6, 0.5, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'fit-nugget' AND i.name = 'Tuz';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 7, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'fit-nugget' AND i.name = 'Pul biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 8, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'fit-nugget' AND i.name = 'Karabiber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 9, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'fit-nugget' AND i.name = 'Köri';

INSERT INTO recipe_tag (recipe_id, tag) SELECT id, 'doyurucu' FROM recipe WHERE slug IN ('etli-kuru-fasulye', 'etsiz-kuru-fasulye', 'sehriyeli-pirinc-pilavi', 'tavuk-sote', 'zencefilli-soya-soslu-tavuk', 'kavurmali-pizza', 'sucuklu-pizza', 'tavuklu-pizza', 'sebzeli-pizza', 'ramen', 'bulgurlu-tavuk');
INSERT INTO recipe_tag (recipe_id, tag) SELECT id, 'saglikli' FROM recipe WHERE slug IN ('mercimek-corbasi', 'menemen', 'etsiz-kuru-fasulye', 'tavuk-sote', 'bulgurlu-tavuk', 'protein-dolu-puding', 'fit-nugget');
INSERT INTO recipe_tag (recipe_id, tag) SELECT id, 'sporcu' FROM recipe WHERE slug IN ('bulgurlu-tavuk', 'protein-dolu-puding', 'fit-nugget');
INSERT INTO recipe_tag (recipe_id, tag) SELECT id, 'tatli' FROM recipe WHERE slug IN ('firin-sutlac', 'protein-dolu-puding');
