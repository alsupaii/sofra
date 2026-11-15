package com.sofra.pricing;

import static com.sofra.pricing.SingleStoreStrategyTest.BEAN;
import static com.sofra.pricing.SingleStoreStrategyTest.OTHER;
import static com.sofra.pricing.SingleStoreStrategyTest.SPRING_ONION;
import static com.sofra.pricing.SingleStoreStrategyTest.STORE;
import static com.sofra.pricing.SingleStoreStrategyTest.T1;
import static com.sofra.pricing.SingleStoreStrategyTest.line;
import static org.assertj.core.api.Assertions.assertThat;

import com.sofra.domain.Ingredient;
import com.sofra.domain.Money;
import com.sofra.domain.StoreChain;
import com.sofra.pricing.SingleStoreStrategyTest.FakeSource;
import java.util.List;
import org.junit.jupiter.api.Test;

/** Samet 10.11: seçili mağazada olmayan malzeme başka mağazadan alınır ve mağazanın adı yazar. */
class StoreWithFallbackStrategyTest {

    static final StoreChain THIRD = new StoreChain(3, "a101", "A101");

    @Test
    void itemsInTheStoreStayThereEvenIfAnotherStoreIsCheaper() {
        var source = new FakeSource().offer(BEAN, STORE, 1, 9000, T1).offer(BEAN, OTHER, 2, 100, T1);
        var priced = (PricingResult.Priced) new StoreWithFallbackStrategy(source, STORE).price(List.of(line(BEAN, 1)));
        assertThat(priced.lines().get(0).offer().chain()).isEqualTo(STORE);
        assertThat(priced.total()).isEqualTo(Money.ofKurus(9000));
    }

    @Test
    void missingItemComesFromTheCheapestOtherStore() {
        var source = new FakeSource().offer(BEAN, STORE, 1, 9000, T1)
                .offer(SPRING_ONION, OTHER, 2, 700, T1).offer(SPRING_ONION, THIRD, 3, 500, T1);
        var priced = (PricingResult.Priced) new StoreWithFallbackStrategy(source, STORE)
                .price(List.of(line(BEAN, 1), line(SPRING_ONION, 1)));
        assertThat(priced.missing()).isEmpty();
        assertThat(priced.lines()).extracting(p -> p.offer().chain().name()).containsExactly("CarrefourSA", "A101");
        assertThat(priced.total()).isEqualTo(Money.ofKurus(9500));
    }

    @Test
    void secondMissingItemReusesTheExtraStoreAlreadyInTheBasket() {
        // Taze soğan yalnız A101'de. Havuç ŞOK'ta biraz daha ucuz ama A101 zaten sepette: üçüncü mağazaya gidilmez.
        var carrot = new Ingredient(31, "Havuç", false);
        var source = new FakeSource().offer(BEAN, STORE, 1, 9000, T1)
                .offer(SPRING_ONION, THIRD, 3, 500, T1)
                .offer(carrot, THIRD, 4, 1200, T1).offer(carrot, OTHER, 5, 1100, T1);
        var priced = (PricingResult.Priced) new StoreWithFallbackStrategy(source, STORE)
                .price(List.of(line(BEAN, 1), line(SPRING_ONION, 1), line(carrot, 1)));
        assertThat(priced.lines()).extracting(p -> p.offer().chain().name()).containsExactly("CarrefourSA", "A101", "A101");
        assertThat(StoreShare.of(priced)).hasSize(2);
    }

    @Test
    void sharesShowHowManyItemsAndHowMuchMoneyGoesToEachStorePreferredFirst() {
        var source = new FakeSource().offer(BEAN, STORE, 1, 9000, T1)
                .offer(SPRING_ONION, THIRD, 3, 500, T1);
        var priced = (PricingResult.Priced) new StoreWithFallbackStrategy(source, STORE)
                .price(List.of(line(BEAN, 1), line(SPRING_ONION, 1)));
        var shares = StoreShare.of(priced);
        assertThat(shares).extracting(s -> s.chain().name()).containsExactly("CarrefourSA", "A101");
        assertThat(shares).extracting(StoreShare::items).containsExactly(1, 1);
        assertThat(shares.get(1).subtotal()).isEqualTo(Money.ofKurus(500));
        assertThat(StoreShare.fromOtherStore(priced.lines().get(1), STORE)).isTrue();
    }

    @Test
    void itemSoldNowhereIsStillListedAsMissing() {
        var parsley = new Ingredient(30, "Maydanoz", false);
        var source = new FakeSource().offer(BEAN, STORE, 1, 9000, T1);
        var priced = (PricingResult.Priced) new StoreWithFallbackStrategy(source, STORE)
                .price(List.of(line(BEAN, 1), line(parsley, 1)));
        assertThat(priced.missingNames()).containsExactly("Maydanoz");
    }
}
