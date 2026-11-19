-- 20.11.2026: 19.11 yenilemesinde hiçbir markette kalmayan malzemelere bugün satılan gerçek ürün bağlandı.
-- Kaynak: marketfiyati.org.tr arama, aynı konum ve 5 km. Eski ürün eşlemesi silinmez; strateji en ucuz satırı seçer.
-- Karaciğer (dana), susam yağı ve soya filizi için 5 km içinde karşılık yok: fiyatsız kalır, uydurulmaz.
-- Bu dosyayı uygulandıktan sonra değiştirme (Flyway checksum).
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('0H1E', 'Somon Dilim Hazır 1 Kg', 'Markasız', '1 KG', TRUE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Somon' AND p.external_id = '0H1E';
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('0DY7', 'Çipura 400-1 Kg 1 Kg', 'Markasız', '1 KG', TRUE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Çipura' AND p.external_id = '0DY7';
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('0G8Z', 'Marines Mezgit Fileto 500 Gr', 'Marines', '500 GR', FALSE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Mezgit' AND p.external_id = '0G8Z';
INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES ('1FEC', 'Tada Közlenmiş Biber 680 Gr', 'Tada', '680 GR', FALSE) ON DUPLICATE KEY UPDATE id = id;
INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = 'Közlenmiş biber' AND p.external_id = '1FEC';

INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 64995, '649,95 ₺/Kg', '2026-11-19 11:31:00' FROM product p, store_chain c WHERE p.external_id = '0H1E' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 29995, '299,95 ₺/Kg', '2026-11-19 11:30:00' FROM product p, store_chain c WHERE p.external_id = '0DY7' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Acıbadem Hıper', 54900, '1.098,00 ₺/Kg', '2026-11-19 11:31:00' FROM product p, store_chain c WHERE p.external_id = '0G8Z' AND c.code = 'carrefour';
INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) SELECT p.id, c.id, 'Istanbul Moda Caddesı Mını', 13495, '198,46 ₺/Kg', '2026-11-19 11:30:00' FROM product p, store_chain c WHERE p.external_id = '1FEC' AND c.code = 'carrefour';
