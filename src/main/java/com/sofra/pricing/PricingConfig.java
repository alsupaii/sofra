package com.sofra.pricing;

import com.sofra.domain.StoreChain;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.JdbcTemplate;

@Configuration
public class PricingConfig {

    /** Web ve masaüstü aynı varsayılan mağazayı kullanır ({@code sofra.magaza} ile değişir). */
    public static final String DEFAULT_STORE_CODE = "carrefour";

    /** Uygulamanın bağlı olduğu mağaza. Fiyat endeksinde en çok malzemeyi karşılayan zincir: CarrefourSA (16.10). */
    @Bean
    CartPricingStrategy cartPricingStrategy(SnapshotPriceSource source, JdbcTemplate jdbc,
            @Value("${sofra.magaza:" + DEFAULT_STORE_CODE + "}") String storeCode) {
        StoreChain store = jdbc.queryForObject("SELECT id, code, name FROM store_chain WHERE code = ?",
                (rs, i) -> new StoreChain(rs.getLong("id"), rs.getString("code"), rs.getString("name")), storeCode);
        // Konsey 10.11: seçili mağazada olmayan malzeme başka mağazadan alınır, satırda mağazanın adı yazar.
        return new StoreWithFallbackStrategy(source, store);
    }
}
