package com.sofra.pricing;

import com.sofra.domain.StoreChain;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.JdbcTemplate;

@Configuration
class PricingConfig {

    /** Uygulamanın bağlı olduğu mağaza. Fiyat endeksinde en çok malzemeyi karşılayan zincir: CarrefourSA (16.10). */
    @Bean
    CartPricingStrategy cartPricingStrategy(SnapshotPriceSource source, JdbcTemplate jdbc,
            @Value("${sofra.magaza:carrefour}") String storeCode) {
        StoreChain store = jdbc.queryForObject("SELECT id, code, name FROM store_chain WHERE code = ?",
                (rs, i) -> new StoreChain(rs.getLong("id"), rs.getString("code"), rs.getString("name")), storeCode);
        // Fiyat yalnız bağlı mağazadan gelir; mağazanın satmadığı malzeme "mağazada yok" listesine düşer.
        // StoreWithFallbackStrategy (başka mağazadan alma) yazıldı ama bilerek bağlanmadı: web testleri ve
        // arayüz sözü "başka zincir gösterme" der. Bağlamak ayrı karardır.
        return new SingleStoreStrategy(source, store);
    }
}
