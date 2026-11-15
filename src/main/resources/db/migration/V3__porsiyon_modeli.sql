-- Porsiyon modeli (16.10): satır "paket sayısı" yerine sayı + birim + kullanılan miktar tutar.
-- Eski tarif satırları V4 tohumunda yeniden yazılır; burada silinir.
DELETE FROM recipe_ingredient;

ALTER TABLE recipe_ingredient
  DROP CHECK chk_package_count,
  DROP COLUMN package_count,
  DROP COLUMN usage_note,
  DROP COLUMN quantity_text,
  ADD COLUMN amount      DECIMAL(8,3) NOT NULL COMMENT 'tarifte yazan sayı, ör. 2',
  ADD COLUMN unit        VARCHAR(30)  NOT NULL COMMENT 'tarifte yazan birim, ör. su bardağı',
  ADD COLUMN used_amount DECIMAL(9,2) NOT NULL DEFAULT 0 COMMENT 'paketle aynı birimde (g, ml, adet); temel malzemede 0',
  ADD CONSTRAINT chk_amount_positive CHECK (amount > 0),
  ADD CONSTRAINT chk_used_amount CHECK (used_amount >= 0);
