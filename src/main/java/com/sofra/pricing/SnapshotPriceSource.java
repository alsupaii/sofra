package com.sofra.pricing;

import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.Product;
import com.sofra.domain.StoreChain;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Veritabanındaki fiyat anlık görüntüsünden teklif verir. İnternet gerekmez. Bir önceki fiyatı da okur (fark için). */
@Repository
public class SnapshotPriceSource implements PriceSource {

    private static final String SQL = """
            SELECT p.id AS pid, p.title, p.pack_label, p.sold_by_weight, c.id AS cid, c.code, c.name AS cname, s.price_kurus, s.index_time,
                   sp.price_kurus AS prev_kurus, sp.index_time AS prev_time
            FROM ingredient_product ip
            JOIN product p ON p.id = ip.product_id
            JOIN price_snapshot s ON s.product_id = p.id
            JOIN store_chain c ON c.id = s.chain_id
            LEFT JOIN price_snapshot sp ON sp.product_id = s.product_id AND sp.chain_id = s.chain_id
              AND sp.index_time = (SELECT MAX(s3.index_time) FROM price_snapshot s3
                                   WHERE s3.product_id = s.product_id AND s3.chain_id = s.chain_id
                                     AND s3.index_time < s.index_time)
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
                        rs.getTimestamp("index_time").toLocalDateTime(),
                        rs.getObject("prev_kurus") == null ? null : Money.ofKurus(rs.getLong("prev_kurus")),
                        rs.getTimestamp("prev_time") == null ? null : rs.getTimestamp("prev_time").toLocalDateTime()),
                ingredientId);
    }
}
