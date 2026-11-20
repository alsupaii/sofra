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
import java.util.List;
import org.junit.jupiter.api.Test;

class PricedLineTest {

    static PricedLine pricedLine(String pack, Quantity quantity, double used) {
        var ing = new Ingredient(1, "Kuru fasulye", false);
        var offer = new Offer(1, new Product(1, "Yurt Kuru Fasulye", pack), new StoreChain(1, "migros", "Migros"),
                Money.ofKurus(8295), LocalDateTime.of(2026, 10, 15, 8, 11));
        return PricedLine.of(new RecipeLine(ing, List.of(quantity), used), offer);
    }

    @Test
    void previousLineTotalUsesSameAmountWithOlderPrice() {
        // Geçmiş yok: fark hesaplanmaz.
        assertThat(weighedOnion(240).previousLineTotal()).isNull();
        // Tartılan: 240 g, 29,90 ₺/kg oldu, önce 24,90 ₺/kg idi -> 5,98 ₺ (önce) ve 7,18 ₺ (şimdi).
        var onion = new Offer(2, new Product(2, "Kuru Soğan Dökme 1 Kg", "1 KG", true), new StoreChain(1, "migros", "Migros"),
                Money.ofKurus(2990), LocalDateTime.of(2026, 11, 20, 8, 0), Money.ofKurus(2490), LocalDateTime.of(2026, 11, 19, 8, 0));
        var weighed = PricedLine.of(new RecipeLine(new Ingredient(2, "Soğan", false), List.of(new Quantity(2, "adet")), 240), onion);
        assertThat(weighed.previousLineTotal()).isEqualTo(Money.ofKurus(598));
        // Paketli: 3 paket x 79,95 ₺ (önce) = 239,85 ₺.
        var beans = new Offer(1, new Product(1, "Yurt Kuru Fasulye", "400 GR"), new StoreChain(1, "migros", "Migros"),
                Money.ofKurus(8295), LocalDateTime.of(2026, 11, 20, 8, 0), Money.ofKurus(7995), LocalDateTime.of(2026, 11, 19, 8, 0));
        var packs = PricedLine.of(new RecipeLine(new Ingredient(1, "Kuru fasulye", false), List.of(new Quantity(5, "su bardağı")), 950), beans);
        assertThat(packs.packages()).isEqualTo(3);
        assertThat(packs.previousLineTotal()).isEqualTo(Money.ofKurus(23985));
    }

    @Test
    void packTextJoinsPackAndUsage() {
        assertThat(pricedLine("400 GR", new Quantity(2, "su bardağı"), 380).packText())
                .isEqualTo("400 g paket, 2 su bardağı kullanılır");
    }

    static PricedLine weighedOnion(double usedGrams) {
        var ing = new Ingredient(2, "Soğan", false);
        var offer = new Offer(2, new Product(2, "Kuru Soğan Dökme 1 Kg", "1 KG", true),
                new StoreChain(1, "migros", "Migros"), Money.ofKurus(2990), LocalDateTime.of(2026, 10, 15, 8, 15));
        return PricedLine.of(new RecipeLine(ing, List.of(new Quantity(2, "adet")), usedGrams), offer);
    }

    @Test
    void looseProduceIsPricedByUsedGramsNotByWholeKilo() {
 // kişi azalınca soğanın fiyatı düşmeli. 240 g x 29,90 ₺/kg = 7,18 ₺ (1 kg değil)
        var line = weighedOnion(240);
        assertThat(line.weighed()).isTrue();
        assertThat(line.lineTotal()).isEqualTo(Money.ofKurus(718));
        assertThat(weighedOnion(120).lineTotal()).isEqualTo(Money.ofKurus(359));
    }

    @Test
    void looseProduceTextShowsWeighedGramsWithoutPackSize() {
        assertThat(weighedOnion(243).packText()).isEqualTo("tartıyla 240 g, 2 adet kullanılır");
        assertThat(weighedOnion(243).buyText()).isEqualTo("Kuru Soğan Dökme, tartıyla 240 g, 2 adet kullanılır");
    }

    @Test
    void packagedProductBuyTextKeepsTitleAndMultiplier() {
        assertThat(pricedLine("400 GR", new Quantity(5, "su bardağı"), 950).buyText())
                .isEqualTo("Yurt Kuru Fasulye x3, 5 su bardağı kullanılır");
    }

    @Test
    void extraPackagesAreAddedToWhatTheRecipeNeeds() {
 // ürünü açıp çoğaltabilmeli. Tarif 1 paket ister, kullanıcı 2 fazla der: 3 paket.
        var ing = new Ingredient(1, "Kuru fasulye", false);
        var offer = new Offer(1, new Product(1, "Yurt Kuru Fasulye", "400 GR"), new StoreChain(1, "migros", "Migros"),
                Money.ofKurus(8295), LocalDateTime.of(2026, 10, 15, 8, 11));
        var line = PricedLine.of(new RecipeLine(ing, List.of(new Quantity(2, "su bardağı")), 380).withExtra(2), offer);
        assertThat(line.packages()).isEqualTo(3);
        assertThat(line.lineTotal()).isEqualTo(Money.ofKurus(8295 * 3));
        assertThat(line.packText()).isEqualTo("400 g paket x3 (2 fazla), 2 su bardağı kullanılır");
    }

    @Test
    void extraOnLooseProduceAddsHundredGramsEach() {
        var ing = new Ingredient(2, "Soğan", false);
        var offer = new Offer(2, new Product(2, "Kuru Soğan Dökme 1 Kg", "1 KG", true),
                new StoreChain(1, "migros", "Migros"), Money.ofKurus(2990), LocalDateTime.of(2026, 10, 15, 8, 15));
        var line = PricedLine.of(new RecipeLine(ing, List.of(new Quantity(2, "adet")), 240).withExtra(1), offer);
        assertThat(line.lineTotal()).isEqualTo(Money.ofKurus(1017)); // 340 g x 29,90 ₺/kg
        assertThat(line.packText()).isEqualTo("tartıyla 340 g (100 g fazla), 2 adet kullanılır");
    }

    @Test
    void packTextShowsMultiplierAboveOne() {
        var line = pricedLine("400 GR", new Quantity(5, "su bardağı"), 950);
        assertThat(line.packages()).isEqualTo(3);
        assertThat(line.lineTotal()).isEqualTo(Money.ofKurus(8295 * 3));
        assertThat(line.packText()).isEqualTo("400 g paket x3, 5 su bardağı kullanılır");
    }
}
