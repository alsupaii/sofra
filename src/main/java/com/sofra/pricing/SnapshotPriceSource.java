package com.sofra.pricing;

import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.Product;
import com.sofra.domain.StoreChain;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Veritabanındaki fiyat anlık görüntüsünden teklif verir. İnternet gerekmez. */
@Repository
public class SnapshotPriceSource implements PriceSource {

    private static final String SQL = """
            SELECT p.id AS pid, p.title, p.pack_label, p.sold_by_weight, c.id AS cid, c.code, c.name AS cname, s.price_kurus, s.index_time
            FROM ingredient_product ip
            JOIN product p ON p.id = ip.product_id
            JOIN price_snapshot s ON s.product_id = p.id
            JOIN store_chain c ON c.id = s.chain_id
            WHERE ip.ingredient_id = ?
              AND s.index_time = (SELECT MAX(s2.index_time) FROM price_snapshot s2
                                  WHERE s2.product_id = s.product_id AND s2.chain_id = s.chain_id)
            ORDER BY c.id, p.id
            """;

    private final JdbcTemplate jdbc;

    public SnapshotPriceSource(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public List<Offer> offersFor(long ingredientId) {
        return jdbc.query(SQL,
                (rs, n) -> new Offer(
                        ingredientId,
                        new Product(rs.getLong("pid"), rs.getString("title"), rs.getString("pack_label"),
                                rs.getBoolean("sold_by_weight")),
                        new StoreChain(rs.getLong("cid"), rs.getString("code"), rs.getString("cname")),
                        Money.ofKurus(rs.getLong("price_kurus")),
                        rs.getTimestamp("index_time").toLocalDateTime()),
                ingredientId);
    }
}
