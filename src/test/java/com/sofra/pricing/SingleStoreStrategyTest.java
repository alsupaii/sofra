package com.sofra.pricing;

import static org.assertj.core.api.Assertions.assertThat;

import com.sofra.domain.Ingredient;
import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.Product;
import com.sofra.domain.Quantity;
import com.sofra.domain.RecipeLine;
import com.sofra.domain.StoreChain;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.Test;

/** Samet 16.10: uygulama tek mağazanın programına girer; fiyat yalnız o mağazadan gelir, market karşılaştırması yok. */
class SingleStoreStrategyTest {

    static final StoreChain STORE = new StoreChain(1, "carrefour", "CarrefourSA");
    static final StoreChain OTHER = new StoreChain(2, "sok", "ŞOK");
    static final Ingredient BEAN = new Ingredient(10, "Kuru fasulye", false);
    static final Ingredient ONION = new Ingredient(11, "Soğan", false);
    static final Ingredient SALT = new Ingredient(12, "Tuz", true);
    static final Ingredient SPRING_ONION = new Ingredient(13, "Taze soğan", false);
    static final LocalDateTime T1 = LocalDateTime.of(2026, 10, 15, 8, 11);
    static final LocalDateTime T2 = LocalDateTime.of(2026, 10, 15, 8, 15);

    /** Bellekte sahte kaynak: ingredientId -> teklifler. */
    static class FakeSource implements PriceSource {
        final List<Offer> all = new ArrayList<>();

        FakeSource offer(Ingredient ing, StoreChain chain, long productId, long kurus, LocalDateTime time) {
            return offer(ing, chain, productId, "1 KG", kurus, time);
        }

        FakeSource offer(Ingredient ing, StoreChain chain, long productId, String pack, long kurus, LocalDateTime time) {
            all.add(new Offer(ing.id(), new Product(productId, ing.name() + " " + chain.code(), pack), chain,
                    Money.ofKurus(kurus), time));
            return this;
        }

        @Override
        public List<Offer> offersFor(long ingredientId) {
            return all.stream().filter(o -> o.ingredientId() == ingredientId).toList();
        }
    }

    /** Sahte ürünler 1 kg: kullanılan miktar paket sayısı x 1000 g. */
    static RecipeLine line(Ingredient ing, int packages) {
        return new RecipeLine(ing, List.of(new Quantity(packages, "kg")), packages * 1000.0);
    }

    static PricingResult price(FakeSource source, RecipeLine... lines) {
        return new SingleStoreStrategy(source, STORE).price(List.of(lines));
    }

    @Test
    void usesOnlyTheStoresPricesEvenWhenAnotherChainIsCheaper() {
        var source = new FakeSource()
                .offer(BEAN, STORE, 1, 8295, T1).offer(ONION, STORE, 2, 3495, T2)
                .offer(BEAN, OTHER, 3, 100, T1).offer(ONION, OTHER, 4, 100, T1);
        var priced = (PricingResult.Priced) price(source, line(BEAN, 1), line(ONION, 1));

        assertThat(priced.chain().name()).isEqualTo("CarrefourSA");
        assertThat(priced.total()).isEqualTo(Money.ofKurus(11790));
        assertThat(priced.oldestPriceTime()).isEqualTo(T1);
        assertThat(priced.missing()).isEmpty();
    }

    @Test
    void itemTheStoreDoesNotSellIsListedAsMissingAndTheRestIsStillPriced() {
        // Ramen: taze soğan mağazada yok. Eskiden tüm tarifin fiyatı kayboluyordu; artık kalanı fiyatlanır.
        var source = new FakeSource().offer(BEAN, STORE, 1, 1000, T1).offer(SPRING_ONION, OTHER, 9, 500, T1);
        var priced = (PricingResult.Priced) price(source, line(BEAN, 1), line(SPRING_ONION, 1));

        assertThat(priced.total()).isEqualTo(Money.ofKurus(1000));
        assertThat(priced.lines()).hasSize(1);
        assertThat(priced.missingNames()).containsExactly("Taze soğan");
    }

    @Test
    void nothingSoldInTheStoreIsNotInStore() {
        var result = (PricingResult.NotInStore) price(new FakeSource(), line(SPRING_ONION, 1));
        assertThat(result.chain().name()).isEqualTo("CarrefourSA");
        assertThat(result.missingNames()).containsExactly("Taze soğan");
    }

    @Test
    void multipliesByPackageCount() {
        var priced = (PricingResult.Priced) price(new FakeSource().offer(BEAN, STORE, 1, 1000, T1), line(BEAN, 3));
        assertThat(priced.total()).isEqualTo(Money.ofKurus(3000));
        assertThat(priced.lines().get(0).lineTotal()).isEqualTo(Money.ofKurus(3000));
    }

    @Test
    void picksCheapestProductInsideTheStore() {
        var source = new FakeSource().offer(BEAN, STORE, 1, 900, T1).offer(BEAN, STORE, 2, 700, T1);
        var priced = (PricingResult.Priced) price(source, line(BEAN, 1));
        assertThat(priced.lines().get(0).offer().product().id()).isEqualTo(2);
    }

    @Test
    void comparesProductsByWhatTheLineReallyCosts() {
        // 180 g gerekir: 100 g x2 = 199,90 TL; 250 g x1 = 155,00 TL. Paket fiyatı düşük olan değil, toplamı düşük olan seçilir.
        var source = new FakeSource()
                .offer(BEAN, STORE, 1, "100 GR", 9995, T1).offer(BEAN, STORE, 2, "250 GR", 15500, T1);
        var line = new RecipeLine(BEAN, List.of(new Quantity(12, "yemek kaşığı")), 180);
        var priced = (PricingResult.Priced) price(source, line);
        assertThat(priced.lines().get(0).offer().product().id()).isEqualTo(2);
        assertThat(priced.total()).isEqualTo(Money.ofKurus(15500));
    }

    @Test
    void staplesAndSmallAmountsAreNotPriced() {
        // tuz temel malzeme; pizzada 1 çay kaşığı şeker 1 kg şeker aldırmaz (kullanılan miktar 0 = evde var)
        var sugar = new Ingredient(20, "Toz şeker", false);
        var source = new FakeSource().offer(BEAN, STORE, 1, 1000, T1).offer(sugar, STORE, 5, 4000, T1);
        var pinch = new RecipeLine(sugar, List.of(new Quantity(1, "çay kaşığı")), 0);
        var priced = (PricingResult.Priced) price(source, line(BEAN, 1), line(SALT, 1), pinch);
        assertThat(priced.lines()).hasSize(1);
        assertThat(priced.missing()).isEmpty();
        assertThat(priced.total()).isEqualTo(Money.ofKurus(1000));
    }

    @Test
    void onlyStaplesMeansNothingToBuy() {
        assertThat(price(new FakeSource(), line(SALT, 1))).isInstanceOf(PricingResult.NothingToBuy.class);
    }
}
