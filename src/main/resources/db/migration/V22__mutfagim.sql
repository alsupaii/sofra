-- Mutfağım (20.11.2026): favori, pişirdim damgası, haftalık menü ve haftalık bütçe.
-- Hepsi giriş yapan kullanıcıya bağlı. Kullanıcı ya da tarif silinince satırları da silinir (ON DELETE CASCADE).

CREATE TABLE favorite (
  user_id    BIGINT NOT NULL,
  recipe_id  BIGINT NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, recipe_id),
  CONSTRAINT fk_fav_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT fk_fav_recipe FOREIGN KEY (recipe_id) REFERENCES recipe (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Her "Pişirdim" bir damga. Aynı tarif birden çok kez pişirilebilir.
CREATE TABLE cooked (
  id        BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id   BIGINT NOT NULL,
  recipe_id BIGINT NOT NULL,
  cooked_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX ix_cooked_user (user_id, cooked_at),
  CONSTRAINT fk_cooked_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT fk_cooked_recipe FOREIGN KEY (recipe_id) REFERENCES recipe (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Haftalık menü: gün başına bir tarif. day: 1 = Pazartesi, 7 = Pazar.
CREATE TABLE menu_day (
  user_id   BIGINT NOT NULL,
  day       TINYINT UNSIGNED NOT NULL,
  recipe_id BIGINT NOT NULL,
  PRIMARY KEY (user_id, day),
  CONSTRAINT ck_menu_day CHECK (day BETWEEN 1 AND 7),
  CONSTRAINT fk_menu_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT fk_menu_recipe FOREIGN KEY (recipe_id) REFERENCES recipe (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Haftalık bütçe, lira. NULL: bütçe yok.
CREATE TABLE kitchen_budget (
  user_id BIGINT NOT NULL PRIMARY KEY,
  lira    INT UNSIGNED NOT NULL,
  CONSTRAINT ck_budget CHECK (lira BETWEEN 1 AND 100000),
  CONSTRAINT fk_budget_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
