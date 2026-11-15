-- 2026-11-09 konsey kararı: ödeme yok. Sipariş adres, telefon ve kart bilgisi istemez, saklamaz.
-- Sütunlar silinmez, boş bırakılabilir olur: eski demo siparişleri bozulmaz. Yeni siparişte üçü de NULL.
ALTER TABLE orders
  MODIFY address    VARCHAR(300) NULL,
  MODIFY phone      VARCHAR(20)  NULL,
  MODIFY card_last4 CHAR(4)      NULL;
