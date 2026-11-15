package com.sofra.pricing;

import static com.sofra.pricing.SingleStoreStrategyTest.BEAN;
import static com.sofra.pricing.SingleStoreStrategyTest.ONION;
import static com.sofra.pricing.SingleStoreStrategyTest.OTHER;
import static com.sofra.pricing.SingleStoreStrategyTest.SALT;
import static com.sofra.pricing.SingleStoreStrategyTest.STORE;
import static com.sofra.pricing.SingleStoreStrategyTest.T1;
import static com.sofra.pricing.SingleStoreStrategyTest.line;
import static org.assertj.core.api.Assertions.assertThat;

import com.sofra.domain.Money;
import com.sofra.pricing.SingleStoreStrategyTest.FakeSource;
import java.util.List;
import org.junit.jupiter.api.Test;

/** Her malzeme kendi en ucuz mağazasından: toplam tek mağazadan düşük ya da eşit olur. */
class CheapestPerItemStrategyTest {

    @Test
    void eachItemComesFromItsCheapestStore() {
        var source = new FakeSource()
                .offer(BEAN, STORE, 1, 8000, T1).offer(BEAN, OTHER, 2, 7000, T1)
                .offer(ONION, STORE, 3, 3000, T1).offer(ONION, OTHER, 4, 3500, T1);
        var priced = (PricingResult.Priced) new CheapestPerItemStrategy(source).price(List.of(line(BEAN, 1), line(ONION, 1)));

        assertThat(priced.total()).isEqualTo(Money.ofKurus(10000));
        assertThat(priced.chain()).isEqualTo(CheapestPerItemStrategy.MIXED);
        assertThat(priced.lines()).extracting(p -> p.offer().chain().code()).containsExactly("sok", "carrefour");
    }

    @Test
    void neverCostsMoreThanASingleStore() {
        var source = new FakeSource()
                .offer(BEAN, STORE, 1, 8000, T1).offer(BEAN, OTHER, 2, 7000, T1)
                .offer(ONION, STORE, 3, 3000, T1).offer(ONION, OTHER, 4, 3500, T1);
        var lines = List.of(line(BEAN, 2), line(ONION, 1));
        var mixed = (PricingResult.Priced) new CheapestPerItemStrategy(source).price(lines);
        var single = (PricingResult.Priced) new SingleStoreStrategy(source, STORE).price(lines);
        assertThat(mixed.total().compareTo(single.total())).isLessThanOrEqualTo(0);
    }

    @Test
    void bothStrategiesShareTheSameTemplateRules() {
        // Ortak akış soyut sınıfta: tuz evde var sayılır, iki stratejide de fiyatlanmaz.
        AbstractPricingStrategy strategy = new CheapestPerItemStrategy(new FakeSource());
        assertThat(strategy.price(List.of(line(SALT, 1)))).isInstanceOf(PricingResult.NothingToBuy.class);
        assertThat(strategy.displayName()).isEqualTo("En ucuz (mağaza karışık)");
    }
}
