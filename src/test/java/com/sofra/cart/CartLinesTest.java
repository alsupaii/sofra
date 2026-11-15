package com.sofra.cart;

import static org.assertj.core.api.Assertions.assertThat;

import com.sofra.domain.Ingredient;
import com.sofra.domain.Quantity;
import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import java.util.List;
import org.junit.jupiter.api.Test;

class CartLinesTest {

    static final Ingredient ONION = new Ingredient(11, "Soğan", false);
    static final Ingredient BUTTER = new Ingredient(10, "Tereyağı", false);

    static Recipe recipe(long id, RecipeLine... lines) {
        return new Recipe(id, "r" + id, "R" + id, 10, 2, List.of("x"), "kaynak", "https://x", "f.jpg", "a", "l", "https://x",
                List.of(lines));
    }

    static RecipeLine butter(double spoons) {
        return new RecipeLine(BUTTER, List.of(new Quantity(spoons, "yemek kaşığı")), spoons * 15);
    }

    @Test
    void sharedIngredientBecomesOneLineWithSummedAmount() {
        var a = recipe(1, butter(2));
        var b = recipe(2, butter(5), new RecipeLine(ONION, List.of(new Quantity(2, "adet orta boy")), 240));

        var merged = CartLines.merge(List.of(a, b));

        assertThat(merged).hasSize(2);
        assertThat(merged.get(0).ingredient()).isEqualTo(BUTTER);
        assertThat(merged.get(0).quantityText()).isEqualTo("7 yemek kaşığı");
        assertThat(merged.get(0).usedAmount()).isEqualTo(105);
        assertThat(merged.get(1).ingredient()).isEqualTo(ONION);
    }

    @Test
    void singleRecipeIsUnchanged() {
        var line = butter(2);
        assertThat(CartLines.merge(List.of(recipe(1, line)))).containsExactly(line);
    }

    @Test
    void emptyListGivesEmptyResult() {
        assertThat(CartLines.merge(List.of())).isEmpty();
    }
}
