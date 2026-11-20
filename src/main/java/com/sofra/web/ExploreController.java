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
import org.springframework.web.bind.annotation.ResponseBody;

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
        List<Card> shown = all.stream().filter(c -> c.recipe().hasPhoto()).toList();
        model.addAttribute("total", all.size());
        model.addAttribute("cards", shown);
        model.addAttribute("drops", MarketNotes.drops(all, 5));
        model.addAttribute("budgets", MarketNotes.budgets(all));
        addStoreLabel(model, shown);
        return "index";
    }

    /** Tüm tarifler: ayrı sayfa. hedef=sporcu gibi bir etiketle, butce=300 ile toplam fiyata göre süzülür. */
    @GetMapping("/tarifler")
    public String all(@RequestParam(name = "hedef", required = false) String goal,
            @RequestParam(name = "butce", required = false) Integer budget,
            @CookieValue(name = IntroController.SERVINGS, required = false) String servings, Locale locale,
            Model model) {
        Optional<Goal> chosen = Goal.fromCode(goal == null ? "" : goal);
        List<Card> all = cards(servings, Lang.of(locale));
        model.addAttribute("goals", Goal.values());
        model.addAttribute("chosen", chosen.orElse(null));
        List<Card> shown = chosen.map(g -> all.stream().filter(c -> c.tags().contains(g)).toList()).orElse(all);
        Integer chosenBudget = MarketNotes.known(budget) ? budget : null;
        if (chosenBudget != null) {
            shown = shown.stream().filter(c -> MarketNotes.within(c, chosenBudget)).toList();
        }
        model.addAttribute("budget", chosenBudget);
        model.addAttribute("budgets", MarketNotes.budgets(all));
        model.addAttribute("cards", shown);
        model.addAttribute("total", shown.size());
        addStoreLabel(model, shown);
        return "tarifler";
    }

    /**
     * Girişteki "Fiyatlar ..." cümlesi için mağaza adı. Gösterilen tarifler birden çok mağazadan fiyat alıyorsa
     * "CarrefourSA + Tarım Kredi" yazılır ve {@code storeMulti} true olur; tek mağazada seçili mağazanın adı kalır.
     */
    private void addStoreLabel(Model model, List<Card> shown) {
        Set<String> names = new java.util.TreeSet<>();
        shown.stream().filter(c -> c.priced() != null).forEach(c -> c.priced().lines()
                .forEach(l -> names.add(l.offer().chain().name())));
        String selected = strategy.store().name();
        boolean multi = names.size() > 1;
        model.addAttribute("storeMulti", multi);
        model.addAttribute("storeLabel", multi ? PricingResult.Priced.joinStoreNames(selected, names) : selected);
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

    /** Tünel: tariflerin tabaklarından 3D tünel (three.js). Veriyi {@code /tunel/veri} verir; CSP satır içi betiğe izin vermez. */
    @GetMapping("/tunel")
    public String tunnel() {
        return "tunel";
    }

    /** Tünelin tabakları: fotoğrafı olan tarifler, seçili kişi sayısıyla fiyatlanmış. */
    @GetMapping(value = "/tunel/veri", produces = "application/json")
    @ResponseBody
    public List<Map<String, Object>> tunnelData(
            @CookieValue(name = IntroController.SERVINGS, required = false) String servings, Locale locale) {
        Lang lang = Lang.of(locale);
        return cards(servings, lang).stream().filter(c -> c.recipe().hasPhoto()).map(c -> {
            Map<String, Object> m = new java.util.LinkedHashMap<>();
            m.put("slug", c.recipe().slug());
            m.put("title", c.recipe().title());
            m.put("photo", c.recipe().photoPath());
            m.put("minutes", c.recipe().cookMinutes());
            m.put("servings", c.recipe().servings());
            m.put("price", c.priced() == null ? null : c.priced().total().format(lang));
            m.put("unpriced", c.priced() == null ? 0 : c.priced().missing().size());
            return m;
        }).toList();
    }

    @GetMapping("/gorseller")
    public String credits(Locale locale, Model model) {
        model.addAttribute("recipes", recipes.findAll(Lang.of(locale)));
        return "gorseller";
    }
}
