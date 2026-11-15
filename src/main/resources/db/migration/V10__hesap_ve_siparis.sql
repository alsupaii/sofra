-- Hesap ve demo sipariş (16.10). Gerçek ödeme yok: kart numarası saklanmaz, yalnız son 4 hane.
-- Bu göçten sonra tohum göçleri tarif ve ürün SİLEMEZ: siparişler onlara bağlı. Yeni veri INSERT/UPDATE ile gelir.

CREATE TABLE users (
  id               BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  email            VARCHAR(190) NOT NULL,
  display_name     VARCHAR(60) NOT NULL,
  password_hash    CHAR(60) NOT NULL,                     -- BCrypt özeti; şifrenin kendisi hiç yazılmaz
  default_servings TINYINT UNSIGNED NOT NULL DEFAULT 4,
  created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_users_email UNIQUE (email),
  CONSTRAINT ck_users_servings CHECK (default_servings BETWEEN 1 AND 12)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tetikleyici 1: e-posta her zaman küçük harf ve boşluksuz kaydedilir ("Ali@X.com " ile "ali@x.com" aynı hesap).
CREATE TRIGGER trg_users_email_normalize BEFORE INSERT ON users
FOR EACH ROW SET NEW.email = LOWER(TRIM(NEW.email));

CREATE TABLE orders (
  id            BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id       BIGINT NOT NULL,
  chain_id      TINYINT UNSIGNED NOT NULL,
  status        ENUM('ALINDI', 'IPTAL') NOT NULL DEFAULT 'ALINDI',
  address       VARCHAR(300) NOT NULL,
  phone         VARCHAR(20) NOT NULL,
  delivery_slot VARCHAR(40) NOT NULL,
  card_last4    CHAR(4) NOT NULL,
  item_count    INT NOT NULL DEFAULT 0,      -- tetikleyici 2 doldurur
  total_kurus   BIGINT NOT NULL DEFAULT 0,   -- tetikleyici 2 doldurur
  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT fk_orders_chain FOREIGN KEY (chain_id) REFERENCES store_chain (id),
  INDEX ix_orders_user (user_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Siparişteki tarifler ve kişi sayıları
CREATE TABLE order_recipe (
  order_id  BIGINT NOT NULL,
  recipe_id BIGINT NOT NULL,
  servings  TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (order_id, recipe_id),
  CONSTRAINT fk_or_order FOREIGN KEY (order_id) REFERENCES orders (id),
  CONSTRAINT fk_or_recipe FOREIGN KEY (recipe_id) REFERENCES recipe (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Siparişteki ürünler. Ad ve fiyat sipariş anındaki haliyle kopyalanır: fiyat sonra değişse de sipariş değişmez.
CREATE TABLE order_item (
  id               BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  order_id         BIGINT NOT NULL,
  product_id       BIGINT NOT NULL,
  ingredient_name  VARCHAR(80) NOT NULL,
  product_title    VARCHAR(200) NOT NULL,
  amount_text      VARCHAR(40) NOT NULL,
  line_total_kurus BIGINT NOT NULL,
  CONSTRAINT fk_oi_order FOREIGN KEY (order_id) REFERENCES orders (id),
  CONSTRAINT fk_oi_product FOREIGN KEY (product_id) REFERENCES product (id),
  CONSTRAINT ck_oi_total CHECK (line_total_kurus >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tetikleyici 2: her ürün satırı eklenince siparişin toplamı ve ürün sayısı güncellenir. Uygulama toplamı yazmaz.
CREATE TRIGGER trg_order_item_total AFTER INSERT ON order_item
FOR EACH ROW UPDATE orders
  SET total_kurus = total_kurus + NEW.line_total_kurus, item_count = item_count + 1
  WHERE id = NEW.order_id;

-- Görünüm: sipariş listesi için tek satırlık özet (market adı ve tarifler birleşik).
CREATE VIEW v_order_summary AS
SELECT o.id, o.user_id, c.name AS chain_name, o.status, o.total_kurus, o.item_count, o.delivery_slot, o.created_at,
       (SELECT GROUP_CONCAT(CONCAT(r.title, ' (', orc.servings, ' kişi)') ORDER BY r.title SEPARATOR ', ')
          FROM order_recipe orc JOIN recipe r ON r.id = orc.recipe_id
         WHERE orc.order_id = o.id) AS recipes
  FROM orders o
  JOIN store_chain c ON c.id = o.chain_id;

-- Saklı yordam: kullanıcı yalnız kendi siparişini ve yalnız "ALINDI" durumundayken iptal edebilir.
CREATE PROCEDURE sp_cancel_order(IN p_order_id BIGINT, IN p_user_id BIGINT)
UPDATE orders SET status = 'IPTAL' WHERE id = p_order_id AND user_id = p_user_id AND status = 'ALINDI';
