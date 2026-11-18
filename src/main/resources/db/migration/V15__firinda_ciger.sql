-- 17.10: ürün sahibinin ciğer fotoğrafı fırında ciğer. Tarif fotoğrafa uyar: yemek.com "Fırında Ciğer Sote".
-- Adres (slug) aynı kalır; malzemeler kaynaktaki gibi (400 g ciğer, 3 yk zeytinyağı, 1/2 çk pul biber, 1 çk kekik, 1 çk tuz).
-- Süre: 1 saat buzdolabında dinlenme + 20 dakika fırın. Kaynak fırın sıcaklığı vermiyor; uydurulmadı.
UPDATE recipe SET title = 'Fırında ciğer sote', title_en = 'Oven-Baked Liver Saute', cook_minutes = 80, servings = 2,
  method_text = CONCAT_WS(CHAR(10 USING utf8mb4),
    'Kuşbaşı doğranmış ciğeri süzgece al, fazla kanını süzdür.',
    'Ciğeri bir kaba al. Zeytinyağını, pul biberi, kekiği ve tuzu ekle, karıştır. 1 saat buzdolabında dinlendir.',
    'Ciğeri borcama yay. Önceden ısıtılmış fırında yaklaşık 15-20 dakika pişir. Ara ara karıştır, her tarafı eşit pişsin.',
    'Fırından çıkar, sıcak servis et.'),
  method_text_en = CONCAT_WS(CHAR(10 USING utf8mb4),
    'Put the diced liver in a strainer and let the extra blood drain.',
    'Put the liver in a bowl. Add the olive oil, red pepper flakes, thyme and salt, and mix. Let it rest in the fridge for 1 hour.',
    'Spread the liver in an oven dish. Bake it in a preheated oven for about 15-20 minutes. Stir from time to time so that all sides cook evenly.',
    'Take it out of the oven and serve hot.'),
  source_url = 'https://yemek.com/tarif/firinda-ciger-sote/',
  photo_file = 'ciger-sote.jpg', photo_author = 'Samet', photo_license = '', photo_source_url = ''
WHERE slug = 'ciger-sote';

DELETE ri FROM recipe_ingredient ri JOIN recipe r ON r.id = ri.recipe_id WHERE r.slug = 'ciger-sote';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 1, 400, 'g', 400 FROM recipe r, ingredient i WHERE r.slug = 'ciger-sote' AND i.name = 'Karaciğer';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 2, 3, 'yemek kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'ciger-sote' AND i.name = 'Zeytinyağı';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 3, 0.5, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'ciger-sote' AND i.name = 'Pul biber';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 4, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'ciger-sote' AND i.name = 'Kekik';
INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) SELECT r.id, i.id, 5, 1, 'çay kaşığı', 0 FROM recipe r, ingredient i WHERE r.slug = 'ciger-sote' AND i.name = 'Tuz';
