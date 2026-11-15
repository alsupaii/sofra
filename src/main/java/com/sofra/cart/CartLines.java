package com.sofra.cart;

import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public final class CartLines {

    private CartLines() {
    }

    /**
     * Aynı malzeme birden çok tarifte geçerse tek satır kalır ve miktarlar toplanır. Paket sayısı toplam miktardan
     * hesaplanır: iki tarife bir paket tereyağı yetiyorsa bir paket alınır.
     */
    public static List<RecipeLine> merge(List<Recipe> recipes) {
        Map<Long, RecipeLine> byIngredient = new LinkedHashMap<>();
        for (Recipe recipe : recipes) {
            for (RecipeLine line : recipe.lines()) {
                byIngredient.merge(line.ingredient().id(), line, RecipeLine::combine);
            }
        }
        return List.copyOf(byIngredient.values());
    }
}
