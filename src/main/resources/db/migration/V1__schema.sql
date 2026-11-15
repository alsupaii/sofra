CREATE TABLE store_chain (
  id   TINYINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(20) NOT NULL UNIQUE,
  name VARCHAR(40) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE product (
  id          BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  external_id VARCHAR(40) NOT NULL UNIQUE,
  title       VARCHAR(200) NOT NULL,
  brand       VARCHAR(80) NULL,
  pack_label  VARCHAR(40) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE price_snapshot (
  id              BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  product_id      BIGINT NOT NULL,
  chain_id        TINYINT UNSIGNED NOT NULL,
  depot_name      VARCHAR(120) NOT NULL,
  price_kurus     INT NOT NULL,
  unit_price_text VARCHAR(40) NULL,
  index_time      DATETIME NOT NULL,
  CONSTRAINT chk_price_positive CHECK (price_kurus > 0),
  CONSTRAINT fk_snapshot_product FOREIGN KEY (product_id) REFERENCES product (id),
  CONSTRAINT fk_snapshot_chain FOREIGN KEY (chain_id) REFERENCES store_chain (id),
  INDEX idx_snapshot_lookup (product_id, chain_id, index_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE ingredient (
  id        BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name      VARCHAR(80) NOT NULL UNIQUE,
  is_staple BOOLEAN NOT NULL DEFAULT FALSE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE ingredient_product (
  ingredient_id BIGINT NOT NULL,
  product_id    BIGINT NOT NULL,
  PRIMARY KEY (ingredient_id, product_id),
  CONSTRAINT fk_ip_ingredient FOREIGN KEY (ingredient_id) REFERENCES ingredient (id),
  CONSTRAINT fk_ip_product FOREIGN KEY (product_id) REFERENCES product (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE recipe (
  id               BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  slug             VARCHAR(80) NOT NULL UNIQUE,
  title            VARCHAR(120) NOT NULL,
  cook_minutes     SMALLINT UNSIGNED NOT NULL,
  servings         TINYINT UNSIGNED NOT NULL,
  method_text      TEXT NOT NULL,
  source_name      VARCHAR(60) NOT NULL,
  source_url       VARCHAR(300) NOT NULL,
  photo_file       VARCHAR(120) NOT NULL,
  photo_author     VARCHAR(120) NOT NULL,
  photo_license    VARCHAR(40) NOT NULL,
  photo_source_url VARCHAR(300) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE recipe_ingredient (
  recipe_id     BIGINT NOT NULL,
  ingredient_id BIGINT NOT NULL,
  sort_order    TINYINT UNSIGNED NOT NULL,
  quantity_text VARCHAR(60) NOT NULL,
  usage_note    VARCHAR(80) NOT NULL DEFAULT '',
  package_count TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (recipe_id, ingredient_id),
  CONSTRAINT chk_package_count CHECK (package_count >= 1),
  CONSTRAINT fk_ri_recipe FOREIGN KEY (recipe_id) REFERENCES recipe (id),
  CONSTRAINT fk_ri_ingredient FOREIGN KEY (ingredient_id) REFERENCES ingredient (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
