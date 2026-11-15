package com.sofra.domain;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import org.junit.jupiter.api.Test;

class RecipeLineTest {

    static final Ingredient BUTTER = new Ingredient(1, "Tereyağı", false);

    static RecipeLine butter(double spoons) {
        return new RecipeLine(BUTTER, List.of(new Quantity(spoons, "yemek kaşığı")), spoons * 15);
    }

    @Test
    void onePackWhenUsedAmountFits() {
        assertThat(butter(2).packagesFor(new Product(1, "x", "250 GR"))).isEqualTo(1);
    }

    @Test
    void smallPacksMultiply() {
        // 12 kaşık = 180 g. 100 g paketten 2 tane gerekir.
        assertThat(butter(12).packagesFor(new Product(1, "x", "100 GR"))).isEqualTo(2);
    }

    @Test
    void fivePercentOverPackStillCountsAsOne() {
        // 7 kaşık = 105 g, 100 g paket. Ölçüler yaklaşık olduğu için %5 tolerans.
        assertThat(butter(7).packagesFor(new Product(1, "x", "100 GR"))).isEqualTo(1);
    }

    @Test
    void unknownAmountOrPackBuysOnePack() {
        var line = new RecipeLine(BUTTER, List.of(new Quantity(1, "paket")), 0);
        assertThat(line.packagesFor(new Product(1, "x", "250 GR"))).isEqualTo(1);
        assertThat(butter(30).packagesFor(new Product(1, "x", "paket"))).isEqualTo(1);
    }

    @Test
    void scalingChangesQuantityAndUsedAmount() {
        var scaled = butter(3).scaled(2);
        assertThat(scaled.quantityText()).isEqualTo("6 yemek kaşığı");
        assertThat(scaled.usedAmount()).isEqualTo(90);
    }

    @Test
    void combineAddsSameUnitAndKeepsOtherUnits() {
        var onion = new Ingredient(2, "Soğan", false);
        var a = new RecipeLine(onion, List.of(new Quantity(2, "adet orta boy")), 240);
        var b = new RecipeLine(onion, List.of(new Quantity(1, "adet orta boy")), 120);
        var c = new RecipeLine(onion, List.of(new Quantity(1, "adet büyük")), 200);

        var all = a.combine(b).combine(c);

        assertThat(all.quantityText()).isEqualTo("3 adet orta boy + 1 adet büyük");
        assertThat(all.usedAmount()).isEqualTo(560);
    }
}
