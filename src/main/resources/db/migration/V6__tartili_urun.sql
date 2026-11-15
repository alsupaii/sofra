-- Tartıyla satılan ürün (Samet, 16.10.2026: kişi azalınca soğanın, patatesin fiyatı düşmeli).
-- Dökme sebze markasız ve "1 KG" etiketli gelir; fiyatı kilo fiyatıdır. Uygulama kullanılan gramı fiyatlar.
-- Paketli ürünler (mercimek, salça, "Havuç Paket 350 Gr"...) tam paket kalır.
ALTER TABLE product ADD COLUMN sold_by_weight BOOLEAN NOT NULL DEFAULT FALSE;

UPDATE product p
   SET p.sold_by_weight = TRUE
 WHERE p.brand = 'Markasız'
   AND p.pack_label = '1 KG'
   AND EXISTS (SELECT 1 FROM ingredient_product ip JOIN ingredient i ON i.id = ip.ingredient_id
                WHERE ip.product_id = p.id
                  AND i.name IN ('Soğan', 'Domates', 'Patates', 'Havuç', 'Sivri biber'));
