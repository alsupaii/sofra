package com.sofra;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;

@Transactional
class SchemaTest extends IntegrationTest {

    @Autowired
    JdbcTemplate jdbc;

    @Test
    void allTablesExist() {
        List<String> names = jdbc.queryForList(
                "SELECT table_name FROM information_schema.tables "
                        + "WHERE table_schema = DATABASE() AND table_type = 'BASE TABLE' "
                        + "AND table_name <> 'flyway_schema_history'",
                String.class);
        assertThat(names).containsExactlyInAnyOrder(
                "store_chain", "product", "price_snapshot", "ingredient", "ingredient_product", "recipe",
                "recipe_ingredient", "recipe_tag", "users", "orders", "order_recipe", "order_item",
                "favorite", "cooked", "menu_day", "kitchen_budget");
    }

    @Test
    void databaseHasTheTwoTriggersTheViewAndTheProcedure() {
        assertThat(jdbc.queryForList("SELECT trigger_name FROM information_schema.triggers "
                + "WHERE trigger_schema = DATABASE()", String.class))
                .containsExactlyInAnyOrder("trg_users_email_normalize", "trg_order_item_total");
        assertThat(jdbc.queryForList("SELECT table_name FROM information_schema.views "
                + "WHERE table_schema = DATABASE()", String.class)).containsExactly("v_order_summary");
        assertThat(jdbc.queryForList("SELECT routine_name FROM information_schema.routines "
                + "WHERE routine_schema = DATABASE() AND routine_type = 'PROCEDURE'", String.class))
                .containsExactly("sp_cancel_order");
    }

    @Test
    void zeroPriceIsRejected() {
        jdbc.update("INSERT INTO store_chain (code, name) VALUES ('t', 'Test')");
        jdbc.update("INSERT INTO product (external_id, title, pack_label) VALUES ('T1', 'Test ürün', '1 KG')");
        assertThatThrownBy(() -> jdbc.update(
                "INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, index_time) "
                        + "SELECT p.id, c.id, 'Test şube', 0, NOW() FROM product p, store_chain c "
                        + "WHERE p.external_id = 'T1' AND c.code = 't'"))
                .hasMessageContaining("chk_price_positive");
    }

    @Test
    void zeroAmountIsRejected() {
        jdbc.update("INSERT INTO ingredient (name) VALUES ('Test malzeme')");
        jdbc.update("INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, "
                + "photo_file, photo_author, photo_license, photo_source_url) "
                + "VALUES ('t', 'T', 1, 1, 'x', 's', 'u', 'f', 'a', 'l', 'u')");
        assertThatThrownBy(() -> jdbc.update(
                "INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) "
                        + "SELECT r.id, i.id, 1, 0, 'adet', 0 FROM recipe r, ingredient i "
                        + "WHERE r.slug = 't' AND i.name = 'Test malzeme'"))
                .hasMessageContaining("chk_amount_positive");
    }
}
