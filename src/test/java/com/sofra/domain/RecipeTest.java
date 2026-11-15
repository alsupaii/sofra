package com.sofra.domain;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import org.junit.jupiter.api.Test;

class RecipeTest {

    static Recipe beans() {
        var line = new RecipeLine(new Ingredient(1, "Kuru fasulye", false), List.of(new Quantity(2, "su bardağı")), 380);
        return new Recipe(1, "fasulye", "Fasulye", 80, 6, List.of("Pişir."), "yemek.com", "https://x", "f.jpg", "a", "l",
                "https://x", List.of(line));
    }

    @Test
    void scaledToMoreServingsScalesEveryLine() {
        var eight = beans().scaledTo(8);

        assertThat(eight.servings()).isEqualTo(8);
        assertThat(eight.lines().get(0).quantityText()).isEqualTo("2⅔ su bardağı");
        assertThat(eight.lines().get(0).usedAmount()).isCloseTo(506.67, org.assertj.core.data.Offset.offset(0.01));
    }

    @Test
    void scaledToSameServingsIsUnchanged() {
        assertThat(beans().scaledTo(6)).isEqualTo(beans());
    }

    @Test
    void servingsAreClampedBetweenOneAndTwelve() {
        assertThat(Recipe.clampServings(0)).isEqualTo(1);
        assertThat(Recipe.clampServings(40)).isEqualTo(12);
        assertThat(Recipe.clampServings(5)).isEqualTo(5);
    }
}
