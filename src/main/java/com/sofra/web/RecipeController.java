package com.sofra.web;

import com.sofra.account.CurrentUser;
import com.sofra.cart.CartSession;
import com.sofra.domain.Lang;
import com.sofra.domain.Recipe;
import com.sofra.kitchen.KitchenRepository;
import com.sofra.pricing.CartPricingStrategy;
import com.sofra.recipe.RecipeRepository;
import java.util.Locale;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.CookieValue;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.server.ResponseStatusException;

@Controller
public class RecipeController {

    private final RecipeRepository recipes;
    private final CartPricingStrategy strategy;
    private final CartSession cart;
    private final CurrentUser user;
    private final KitchenRepository kitchen;

    public RecipeController(RecipeRepository recipes, CartPricingStrategy strategy, CartSession cart,
            CurrentUser user, KitchenRepository kitchen) {
        this.recipes = recipes;
        this.strategy = strategy;
        this.cart = cart;
        this.user = user;
        this.kitchen = kitchen;
    }

    /**
     * Tarif sayfası. ?kisi=8 ile miktarlar ve fiyat 8 kişiye göre hesaplanır (1 ile 12 arası).
     * kisi yoksa: giriş yapan kullanıcının varsayılanı, sonra tanıtımda seçilen, sonra tarifin kendi kişi sayısı.
     */
    @GetMapping("/tarif/{slug}")
    public String recipe(@PathVariable String slug, @RequestParam(name = "kisi", required = false) Integer kisi,
            @CookieValue(name = IntroController.SERVINGS, required = false) String servingsCookie, Locale locale,
            Model model) {
        Recipe base = recipes.findBySlug(slug, Lang.of(locale)).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        Integer preferred = IntroController.servingsFrom(servingsCookie);
        int servings = Recipe.clampServings(kisi != null ? kisi
                : user.loggedIn() ? user.get().defaultServings() : preferred != null ? preferred : base.servings());
        Recipe recipe = base.scaledTo(servings);
        model.addAttribute("recipe", recipe);
        model.addAttribute("fewer", Math.max(Recipe.MIN_SERVINGS, servings - 1));
        model.addAttribute("more", Math.min(Recipe.MAX_SERVINGS, servings + 1));
        model.addAttribute("inCart", cart.items().containsKey(slug));
        model.addAttribute("back", "/tarif/" + recipe.slug() + "?kisi=" + servings);
        ShoppingView.addTo(model, recipe.lines(), cart, strategy);
        if (user.loggedIn()) {
            long me = user.get().id();
            model.addAttribute("favorite", kitchen.isFavorite(me, base.id()));
            model.addAttribute("cookedTimes", kitchen.cookedTimes(me, base.id()));
            model.addAttribute("menuDays", kitchen.menu(me).entrySet().stream()
                    .filter(e -> e.getValue().equals(base.slug()))
                    .map(e -> java.time.DayOfWeek.of(e.getKey()).getDisplayName(java.time.format.TextStyle.SHORT, locale))
                    .toList());
            model.addAttribute("today", java.time.LocalDate.now().getDayOfWeek().getValue());
            model.addAttribute("weekDays", java.util.stream.IntStream.rangeClosed(1, 7).boxed()
                    .collect(java.util.stream.Collectors.toMap(d -> d,
                            d -> java.time.DayOfWeek.of(d).getDisplayName(java.time.format.TextStyle.FULL, locale),
                            (a, b) -> a, java.util.TreeMap::new)));
        }
        return "tarif";
    }
}
