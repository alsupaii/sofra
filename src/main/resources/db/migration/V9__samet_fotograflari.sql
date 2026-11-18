-- 16.10: Ürün sahibi ilk 5 tarifin Commons fotoğraflarını beğenmedi, yenilerini verdi (gelen-foto/).
-- Dosya adları aynı kaldı; yalnız fotoğraf bilgisi değişir. ürün sahibinin fotoğraflarında kaynak ve lisans satırı yazılmaz.
UPDATE recipe SET photo_author = 'Samet', photo_license = '', photo_source_url = ''
WHERE slug IN ('etli-kuru-fasulye', 'etsiz-kuru-fasulye', 'mercimek-corbasi', 'menemen', 'sehriyeli-pirinc-pilavi');
