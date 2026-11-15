-- 10.11: Tüm yemek görselleri Sofra'nın kendi çizimi (Samet'in isteği: çağdaş soyut, "kesik kâğıt" tarzı).
-- Koddan çizildi (Python, PIL): tepeden bakış, renkler gerçek fotoğraflara bakılarak seçildi. Fotoğraf değildir.
-- Lisans: CC0 (kendi eserimiz). Eski fotoğraf dosyaları yerinde duruyor.
UPDATE recipe SET photo_file = CONCAT(slug, '-cizim.jpg'), photo_author = 'Sofra', photo_license = 'CC0', photo_source_url = '';
