package com.sofra.web;

import com.sofra.cart.CartSession;
import com.sofra.domain.Lang;
import com.sofra.domain.Recipe;
import com.sofra.pricing.CartPricingStrategy;
import com.sofra.recipe.RecipeRepository;
import java.util.List;
import java.util.Locale;
import java.util.stream.Collectors;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.server.ResponseStatusException;

@Controller
public class CartController {

    private final RecipeRepository recipes;
    private final CartSession cart;
    private final CartPricingStrategy strategy;
    private final CartContents contents;

    public CartController(RecipeRepository recipes, CartSession cart, CartPricingStrategy strategy,
            CartContents contents) {
        this.recipes = recipes;
        this.cart = cart;
        this.strategy = strategy;
        this.contents = contents;
    }

    /** Tarifi sepete koyar. kisi yoksa tarifteki kişi sayısı kullanılır. Tarif sepetteyse kişi sayısı güncellenir. */
    @PostMapping("/sepet/ekle/{slug}")
    public String add(@PathVariable String slug, @RequestParam(name = "kisi", required = false) Integer kisi) {
        Recipe recipe = recipes.findBySlug(slug).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        cart.add(recipe.slug(), kisi == null ? recipe.servings() : kisi);
        return "redirect:/sepet";
    }

    @PostMapping("/sepet/kisi/{slug}")
    public String servings(@PathVariable String slug, @RequestParam("kisi") int kisi) {
        if (cart.items().containsKey(slug)) {
            cart.add(slug, kisi);
        }
        return "redirect:/sepet";
    }

    @PostMapping("/sepet/cikar/{slug}")
    public String remove(@PathVariable String slug) {
        cart.remove(slug);
        return "redirect:/sepet";
    }

    /** Satırı aç, "Evde var, çıkar" de. geri: işlemden sonra dönülecek sayfa (tarif ya da sepet). */
    @PostMapping("/sepet/evde-var/{ingredientId}")
    public String markAtHome(@PathVariable long ingredientId, @RequestParam(name = "geri", required = false) String back) {
        cart.markAtHome(ingredientId);
        return "redirect:" + Redirects.safe(back, "/sepet");
    }

    @PostMapping("/sepet/geri-al/{ingredientId}")
    public String undoAtHome(@PathVariable long ingredientId, @RequestParam(name = "geri", required = false) String back) {
        cart.undoAtHome(ingredientId);
        return "redirect:" + Redirects.safe(back, "/sepet");
    }

    /** Satırı aç, fazla ekle (yon=1) ya da fazlayı azalt (yon=-1). */
    @PostMapping("/sepet/fazla/{ingredientId}")
    public String extra(@PathVariable long ingredientId, @RequestParam("yon") int direction,
            @RequestParam(name = "geri", required = false) String back) {
        cart.changeExtra(ingredientId, Integer.signum(direction));
        return "redirect:" + Redirects.safe(back, "/sepet");
    }

    @GetMapping("/sepet")
    public String show(Locale locale, Model model) {
        List<Recipe> inCart = contents.recipes(Lang.of(locale));
        if (inCart.isEmpty()) {
            model.addAttribute("empty", true);
            return "sepet";
        }
        model.addAttribute("recipes", inCart);
        model.addAttribute("fewer", inCart.stream().collect(Collectors.toMap(Recipe::slug,
                r -> Math.max(Recipe.MIN_SERVINGS, r.servings() - 1))));
        model.addAttribute("more", inCart.stream().collect(Collectors.toMap(Recipe::slug,
                r -> Math.min(Recipe.MAX_SERVINGS, r.servings() + 1))));
        model.addAttribute("back", "/sepet");
        ShoppingView.addCart(model, inCart, cart, strategy);
        return "sepet";
    }
}
