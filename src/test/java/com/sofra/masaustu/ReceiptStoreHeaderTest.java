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
import com.sofra.pricing.StoreWithFallbackStrategy;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDateTime;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

/** Döngü 3: fişin "Mağaza:" satırı, satırlar birden çok mağazadan geliyorsa hepsini söyler. */
class ReceiptStoreHeaderTest {

    static final StoreChain CARREFOUR = new StoreChain(1, "carrefour", "CarrefourSA");
    static final StoreChain TARIM = new StoreChain(2, "tarim-kredi", "Tarım Kredi");
    static final Ingredient BEANS = new Ingredient(1, "Kuru fasulye", false);
    static final Ingredient MEAT = new Ingredient(2, "Dana kuşbaşı", false);

    /** Fasulye CarrefourSA'da, et yalnız Tarım Kredi'de. */
    static final PriceSource SOURCE = id -> id == 1
            ? List.of(offer(1, CARREFOUR, 10000))
            : List.of(offer(2, TARIM, 26000));

    static Offer offer(long ingredient, StoreChain chain, long kurus) {
        return new Offer(ingredient, new Product(ingredient, "Ürün " + ingredient, "1 KG"), chain,
                Money.ofKurus(kurus), LocalDateTime.of(2026, 10, 16, 8, 0));
    }

    static ShoppingCart cart(RecipeLine... lines) {
        Recipe recipe = new Recipe(1, "deneme", "Deneme", 30, 4, List.of("Pişir."), "kaynak", "https://x", "", "", "",
                "", List.of(lines));
        ShoppingCart cart = new ShoppingCart();
        cart.add(new CartItem(recipe));
        return cart;
    }

    static RecipeLine line(Ingredient ingredient) {
        return new RecipeLine(ingredient, List.of(new Quantity(500, "g")), 500);
    }

    static String receipt(Path dir, ShoppingCart cart, StoreChain selected) throws IOException {
        Path file = dir.resolve("fis.txt");
        ReceiptWriter.write(file, cart, new StoreWithFallbackStrategy(SOURCE, selected));
        return Files.readString(file, StandardCharsets.UTF_8);
    }

    @Test
    void headerNamesEveryStoreWhenLinesSpanStores(@TempDir Path dir) throws IOException {
        String text = receipt(dir, cart(line(BEANS), line(MEAT)), CARREFOUR);
        assertThat(text).contains("Mağaza: 2 market (CarrefourSA + Tarım Kredi)");
        assertThat(text).doesNotContain("yoksa başka mağaza");
    }

    @Test
    void headerListsTheSelectedStoreFirst(@TempDir Path dir) throws IOException {
        String text = receipt(dir, cart(line(BEANS), line(MEAT)), TARIM);
        assertThat(text).contains("Mağaza: 2 market (Tarım Kredi + CarrefourSA)");
    }

    @Test
    void headerKeepsTheOldWordingWhenOneStoreIsUsed(@TempDir Path dir) throws IOException {
        String text = receipt(dir, cart(line(BEANS)), CARREFOUR);
        assertThat(text).contains("Mağaza: CarrefourSA (yoksa başka mağaza)").doesNotContain("2 market");
    }
}
