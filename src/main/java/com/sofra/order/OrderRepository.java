package com.sofra.order;

import com.sofra.domain.Lang;
import com.sofra.domain.Money;
import com.sofra.domain.Recipe;
import com.sofra.pricing.PricedLine;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

/**
 * Demo siparişler. Toplamı uygulama yazmaz: order_item'a satır eklenince veritabanı tetikleyicisi
 * (trg_order_item_total) siparişin toplamını ve ürün sayısını günceller.
 */
@Repository
public class OrderRepository {

    /** v_order_summary görünümünden bir satır. */
    public record Summary(long id, String chainName, String status, Money total, int itemCount, String deliverySlot,
            LocalDateTime createdAt, String recipes) {

        public boolean cancelled() {
            return "IPTAL".equals(status);
        }

        public String statusText() {
            return statusText(Lang.TR);
        }

        public String statusText(Lang lang) {
            if (lang == Lang.EN) {
                return cancelled() ? "Cancelled" : "Order received";
            }
            return cancelled() ? "İptal edildi" : "Sipariş alındı";
        }

        Summary withChainName(String name) {
            return new Summary(id, name, status, total, itemCount, deliverySlot, createdAt, recipes);
        }

        Summary withRecipes(String text) {
            return new Summary(id, chainName, status, total, itemCount, deliverySlot, createdAt, text);
        }
    }

    public record Item(String ingredientName, String productTitle, String amountText, Money lineTotal) {
    }

    /** Siparişin seçilen saati. Adres, telefon ve kart saklanmaz (V16). */
    public record Delivery(String slot) {
    }

    private static final RowMapper<Summary> SUMMARY = (rs, n) -> new Summary(rs.getLong("id"),
            rs.getString("chain_name"), rs.getString("status"), Money.ofKurus(rs.getLong("total_kurus")),
            rs.getInt("item_count"), rs.getString("delivery_slot"), rs.getTimestamp("created_at").toLocalDateTime(),
            rs.getString("recipes"));

    private final JdbcTemplate jdbc;

    public OrderRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** Siparişi, tariflerini ve ürünlerini tek işlemde yazar. Biri başarısız olursa hiçbiri yazılmaz. */
    @Transactional
    public long place(long userId, long chainId, Delivery delivery, List<Recipe> recipes, List<PricedLine> lines) {
        var keys = new GeneratedKeyHolder();
        jdbc.update(con -> {
            PreparedStatement ps = con.prepareStatement("INSERT INTO orders (user_id, chain_id, delivery_slot) "
                    + "VALUES (?, ?, ?)", Statement.RETURN_GENERATED_KEYS);
            ps.setLong(1, userId);
            ps.setLong(2, chainId);
            ps.setString(3, delivery.slot());
            return ps;
        }, keys);
        long orderId = keys.getKey().longValue();
        for (Recipe r : recipes) {
            jdbc.update("INSERT INTO order_recipe (order_id, recipe_id, servings) VALUES (?, ?, ?)",
                    orderId, r.id(), r.servings());
        }
        // Malzeme adı her zaman Türkçe saklanır (ekran İngilizce olsa da); gösterimde items(..., lang) çevirir.
        for (PricedLine pl : lines) {
            jdbc.update("INSERT INTO order_item (order_id, product_id, chain_id, ingredient_name, product_title, "
                    + "amount_text, line_total_kurus) SELECT ?, ?, ?, name, ?, ?, ? FROM ingredient WHERE id = ?",
                    orderId, pl.offer().product().id(), pl.offer().chain().id(), pl.offer().product().displayTitle(),
                    pl.amountText(), pl.lineTotal().kurus(), pl.line().ingredient().id());
        }
        return orderId;
    }

    public List<Summary> summaries(long userId) {
        return summaries(userId, Lang.TR);
    }

    public List<Summary> summaries(long userId, Lang lang) {
        return jdbc.query("SELECT * FROM v_order_summary WHERE user_id = ? ORDER BY created_at DESC, id DESC",
                SUMMARY, userId).stream().map(s -> localized(s, lang)).toList();
    }

    /** Yalnız kullanıcının kendi siparişi döner; başkasınınki boş gelir. */
    public Optional<Summary> summary(long orderId, long userId) {
        return summary(orderId, userId, Lang.TR);
    }

    public Optional<Summary> summary(long orderId, long userId, Lang lang) {
        return jdbc.query("SELECT * FROM v_order_summary WHERE id = ? AND user_id = ?", SUMMARY, orderId, userId)
                .stream().findFirst().map(s -> localized(s, lang));
    }

    /**
     * v_order_summary tarif listesini Türkçe yazar ("Menemen (2 kişi)"). İngilizcede aynı liste
     * İngilizce tarif adlarıyla yeniden kurulur: "Menemen (2 people)".
     */
    private Summary localized(Summary summary, Lang lang) {
        Summary s = withAllStores(summary);
        if (lang != Lang.EN) {
            return s;
        }
        String recipes = String.join(", ", jdbc.query("""
                SELECT COALESCE(NULLIF(r.title_en, ''), r.title) AS t, orc.servings
                FROM order_recipe orc JOIN recipe r ON r.id = orc.recipe_id
                WHERE orc.order_id = ? ORDER BY t""",
                (rs, n) -> rs.getString("t") + " (" + rs.getInt("servings")
                        + (rs.getInt("servings") == 1 ? " person)" : " people)"), s.id()));
        return s.withRecipes(recipes);
    }

    /**
     * Sipariş tek mağaza adı saklar (öncelikli mağaza). Satırlar başka mağazadan da gelmiş olabilir; toplamın yanında
     * yalnız öncelikli mağaza yazmasın diye ürünlerin mağazaları okunur. Birden çoksa "A + B" yazılır.
     */
    private Summary withAllStores(Summary s) {
        List<String> names = jdbc.queryForList("""
                SELECT DISTINCT c.name FROM order_item oi JOIN store_chain c ON c.id = oi.chain_id
                WHERE oi.order_id = ?""", String.class, s.id());
        if (names.size() < 2 || !names.contains(s.chainName())) {
            return s;
        }
        List<String> ordered = new java.util.ArrayList<>(names);
        ordered.remove(s.chainName());
        ordered.sort(String::compareTo);
        ordered.add(0, s.chainName());
        return s.withChainName(String.join(" + ", ordered));
    }

    public Delivery delivery(long orderId) {
        return jdbc.queryForObject("SELECT delivery_slot FROM orders WHERE id = ?",
                (rs, n) -> new Delivery(rs.getString(1)), orderId);
    }

    public List<Item> items(long orderId) {
        return items(orderId, Lang.TR);
    }

    /** Satırlar sipariş anındaki Türkçe metinle saklanır; İngilizcede malzeme adı ve paket sayısı çevrilir. */
    public List<Item> items(long orderId, Lang lang) {
        String name = lang == Lang.EN ? "COALESCE(NULLIF(i.name_en, ''), oi.ingredient_name)" : "oi.ingredient_name";
        return jdbc.query("SELECT " + name + ", oi.product_title, oi.amount_text, oi.line_total_kurus FROM order_item oi "
                + "LEFT JOIN ingredient i ON i.name = oi.ingredient_name WHERE oi.order_id = ? ORDER BY oi.id",
                (rs, n) -> new Item(rs.getString(1), rs.getString(2),
                        PricedLine.amountText(rs.getString(3), lang), Money.ofKurus(rs.getLong(4))), orderId);
    }

    /** Saklı yordamı çağırır. Yordam yalnız kullanıcının kendi "ALINDI" siparişini iptal eder. */
    public void cancel(long orderId, long userId) {
        jdbc.update("CALL sp_cancel_order(?, ?)", orderId, userId);
    }
}
