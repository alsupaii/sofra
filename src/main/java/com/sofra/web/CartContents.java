package com.sofra.web;

import com.sofra.cart.CartSession;
import com.sofra.domain.Lang;
import com.sofra.domain.Recipe;
import com.sofra.recipe.RecipeRepository;
import java.util.List;
import org.springframework.stereotype.Component;

/** Sepetteki tarifler, kişi sayısına göre. Sepet ve ödeme sayfası aynı hesabı kullanır. */
@Component
public class CartContents {

    private final RecipeRepository recipes;
    private final CartSession cart;

    public CartContents(RecipeRepository recipes, CartSession cart) {
        this.recipes = recipes;
        this.cart = cart;
    }

    public List<Recipe> recipes() {
        return recipes(Lang.TR);
    }

    public List<Recipe> recipes(Lang lang) {
        return cart.items().entrySet().stream()
                .flatMap(e -> recipes.findBySlug(e.getKey(), lang).map(r -> r.scaledTo(e.getValue())).stream())
                .toList();
    }
}
