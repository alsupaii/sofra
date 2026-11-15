package com.sofra.masaustu;

import static org.assertj.core.api.Assertions.assertThat;

import com.sofra.domain.Ingredient;
import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.Product;
import com.sofra.domain.Quantity;
import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import com.sofra.domain.StoreChain;
import com.sofra.pricing.PriceSource;
import com.sofra.pricing.PricingResult;
import com.sofra.pricing.SingleStoreStrategy;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;
import org.junit.jupiter.api.Test;

/** Samet 10.11: tavuk şişte zeytinyağı "evde var" sayılıyordu ve işaretlenemiyordu. Evde yoksa alınabilmeli. */
class CartItemTest {

    static final StoreChain STORE = new StoreChain(1, "carrefour", "CarrefourSA");
    static final Ingredient CHICKEN = new Ingredient(1, "Tavuk göğsü", false);
    static final Ingredient OLIVE_OIL = new Ingredient(2, "Zeytinyağı", true);
    static final Ingredient PEPPER = new Ingredient(3, "Karabiber", false);

    /** Her malzemeden tek ürün: tavuk 1 kg 200 TL, zeytinyağı 1 L 300 TL, karabiber 50 g 40 TL. */
    static final PriceSource SOURCE = id -> List.of(new Offer(id,
            new Product(id, "Ürün " + id, id == 1 ? "1 KG" : id == 2 ? "1 L" : "50 GR"), STORE,
            Money.ofKurus(id == 1 ? 20000 : id == 2 ? 30000 : 4000), LocalDateTime.of(2026, 10, 16, 8, 0)));

    static Recipe skewers() {
        List<RecipeLine> lines = List.of(
                new RecipeLine(CHICKEN, List.of(new Quantity(500, "g")), 500),
                new RecipeLine(OLIVE_OIL, List.of(new Quantity(2, "yemek kaşığı")), 20),
                new RecipeLine(PEPPER, List.of(new Quantity(1, "çay kaşığı")), 0));
        return new Recipe(1, "tavuk-sis", "Tavuk şiş", 30, 4, List.of("Pişir."), "kaynak", "https://x", "", "", "", "",
                lines);
    }

    static Money total(CartItem item) {
        return ((PricingResult.Priced) new SingleStoreStrategy(SOURCE, STORE).price(item.lines())).total();
    }

    @Test
    void staplesAreAtHomeUntilTheUserSaysTheyAreNot() {
        assertThat(total(new CartItem(skewers()))).isEqualTo(Money.ofKurus(20000));
    }

    @Test
    void oliveOilMarkedAsMissingIsBoughtAsOnePackage() {
        CartItem item = new CartItem(skewers(), Set.of(), Set.of(OLIVE_OIL.id()));
        assertThat(total(item)).isEqualTo(Money.ofKurus(20000 + 30000));
        assertThat(item.toString()).contains("1 temel malzeme alınacak");
    }

    @Test
    void aPinchMarkedAsMissingStillBuysOnePackage() {
        // 1 çay kaşığı karabiber: kullanılan miktar 0 sayılır; evde yoksa bir paket alınır.
        CartItem item = new CartItem(skewers(), Set.of(), Set.of(PEPPER.id()));
        assertThat(total(item)).isEqualTo(Money.ofKurus(20000 + 4000));
    }

    @Test
    void excludedIngredientNeverGoesToTheMarket() {
        CartItem item = new CartItem(skewers(), Set.of(CHICKEN.id()), Set.of(OLIVE_OIL.id()));
        assertThat(item.lines()).extracting(l -> l.ingredient().name()).containsExactly("Zeytinyağı", "Karabiber");
        assertThat(total(item)).isEqualTo(Money.ofKurus(30000));
    }
}
