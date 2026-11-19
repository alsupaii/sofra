-- Döngü 2: bir siparişin satırları birden çok mağazadan gelebilir. Siparişin tek "chain_id"si yalnız öncelikli mağazadır.
-- Satırın gerçek mağazası burada saklanır; eski siparişlerde NULL kalır (arayüz o zaman siparişin mağazasını yazar).
ALTER TABLE order_item
  ADD COLUMN chain_id TINYINT UNSIGNED NULL,
  ADD CONSTRAINT fk_oi_chain FOREIGN KEY (chain_id) REFERENCES store_chain (id);
