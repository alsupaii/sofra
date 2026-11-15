package com.sofra.web;

import com.sofra.account.CurrentUser;
import com.sofra.domain.Lang;
import com.sofra.domain.Recipe;
import com.sofra.pricing.CartPricingStrategy;
import com.sofra.pricing.PricingResult;
import com.sofra.recipe.Goal;
import com.sofra.recipe.RecipeRepository;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.CookieValue;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class ExploreController {

    /** Tabak: tarif, mağazadaki fiyatı (hiç ürün yoksa null) ve etiketleri. */
    public record Card(Recipe recipe, PricingResult.Priced priced, Set<Goal> tags) {
    }

    private final RecipeRepository recipes;
    private final CartPricingStrategy strategy;
    private final CurrentUser user;

    public ExploreController(RecipeRepository recipes, CartPricingStrategy strategy, CurrentUser user) {
        this.recipes = recipes;
        this.strategy = strategy;
        this.user = user;
    }

    /** Keşfet: yemek kaydırma. Girişsiz açılışta önce tanıtım gelir. Kaydırmada yalnız fotoğrafı olan tarifler var. */
    @GetMapping("/")
    public String index(@CookieValue(name = IntroController.SEEN, required = false) String seen,
            @CookieValue(name = IntroController.SERVINGS, required = false) String servings, Locale locale,
            Model model) {
        if (seen == null && !user.loggedIn()) {
            return "redirect:/tanitim";
        }
        List<Card> all = cards(servings, Lang.of(locale));
        model.addAttribute("total", all.size());
        model.addAttribute("cards", all.stream().filter(c -> c.recipe().hasPhoto()).toList());
        return "index";
    }

    /** Tüm tarifler: ayrı sayfa. hedef=sporcu gibi bir etiketle süzülür. */
    @GetMapping("/tarifler")
    public String all(@RequestParam(name = "hedef", required = false) String goal,
            @CookieValue(name = IntroController.SERVINGS, required = false) String servings, Locale locale,
            Model model) {
        Optional<Goal> chosen = Goal.fromCode(goal == null ? "" : goal);
        List<Card> all = cards(servings, Lang.of(locale));
        model.addAttribute("goals", Goal.values());
        model.addAttribute("chosen", chosen.orElse(null));
        List<Card> shown = chosen.map(g -> all.stream().filter(c -> c.tags().contains(g)).toList()).orElse(all);
        model.addAttribute("cards", shown);
        model.addAttribute("total", shown.size());
        return "tarifler";
    }

    /** Kişi sayısı: giriş yapan kullanıcının varsayılanı, yoksa tanıtımda seçilen, yoksa tarifin kendi kişi sayısı. */
    private List<Card> cards(String servingsCookie, Lang lang) {
        Integer preferred = user.loggedIn() ? Integer.valueOf(user.get().defaultServings())
                : IntroController.servingsFrom(servingsCookie);
        Map<String, Set<Goal>> tags = recipes.tagsBySlug();
        return recipes.findAll(lang).stream()
                .map(r -> preferred != null ? r.scaledTo(preferred) : r)
                .map(r -> new Card(r, strategy.price(r.lines()) instanceof PricingResult.Priced p ? p : null,
                        tags.getOrDefault(r.slug(), Set.of())))
                .toList();
    }

    @GetMapping("/gorseller")
    public String credits(Locale locale, Model model) {
        model.addAttribute("recipes", recipes.findAll(Lang.of(locale)));
        return "gorseller";
    }
}
