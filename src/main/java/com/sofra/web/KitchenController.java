package com.sofra.web;

import com.sofra.account.CurrentUser;
import com.sofra.cart.CartSession;
import com.sofra.domain.Lang;
import com.sofra.domain.Money;
import com.sofra.domain.Recipe;
import com.sofra.kitchen.KitchenRepository;
import com.sofra.pricing.CartPricingStrategy;
import com.sofra.pricing.PricingResult;
import com.sofra.recipe.Goal;
import com.sofra.recipe.RecipeRepository;
import java.time.DayOfWeek;
import java.time.format.TextStyle;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.server.ResponseStatusException;

/**
 * Mutfağım: favoriler, pişirdim damgaları ve rozetler, haftalık menü ve bütçe. Yalnız giriş yapan kullanıcı içindir.
 * Giriş yoksa her işlem giriş sayfasına gider ve sonra geldiği sayfaya döner.
 */
@Controller
public class KitchenController {

    /** Menüde bir gün. recipe boşsa gün boş; priced boşsa tarifin fiyatı yok. */
    public record MenuRow(int day, String dayName, Recipe recipe, PricingResult.Priced priced) {
    }

    /** Pişirilen tarif ve kaç kez pişirildiği. */
    public record Stamp(Recipe recipe, int times) {
    }

    /** Rozet: kazanıldıysa renkli, değilse soluk görünür. */
    public record Badge(String text, boolean earned) {
    }

    /** Favori kart: tarif ve fiyatı. */
    public record Fav(Recipe recipe, PricingResult.Priced priced) {
    }

    static final int[] MILESTONES = {1, 5, 10, 25};

    private final KitchenRepository kitchen;
    private final RecipeRepository recipes;
    private final CurrentUser user;
    private final CartPricingStrategy strategy;
    private final CartSession cart;
    private final org.springframework.context.MessageSource messages;

    public KitchenController(KitchenRepository kitchen, RecipeRepository recipes, CurrentUser user,
            CartPricingStrategy strategy, CartSession cart, org.springframework.context.MessageSource messages) {
        this.kitchen = kitchen;
        this.recipes = recipes;
        this.user = user;
        this.strategy = strategy;
        this.cart = cart;
        this.messages = messages;
    }

    @GetMapping("/mutfagim")
    public String page(Locale locale, Model model) {
        if (!user.loggedIn()) {
            return "mutfak-yok";
        }
        long me = user.get().id();
        int servings = user.get().defaultServings();
        Lang lang = Lang.of(locale);
        Map<String, Recipe> bySlug = recipes.findAll(lang).stream()
                .collect(Collectors.toMap(Recipe::slug, Function.identity()));

        Map<Integer, String> menu = kitchen.menu(me);
        List<MenuRow> rows = new ArrayList<>();
        Money total = Money.ZERO;
        int planned = 0;
        int unpriced = 0;
        for (int day = 1; day <= 7; day++) {
            String name = DayOfWeek.of(day).getDisplayName(TextStyle.FULL, locale);
            Recipe r = menu.containsKey(day) ? bySlug.get(menu.get(day)) : null;
            if (r == null) {
                rows.add(new MenuRow(day, name, null, null));
                continue;
            }
            Recipe scaled = r.scaledTo(servings);
            PricingResult.Priced priced = price(scaled);
            planned++;
            if (priced == null || !priced.missing().isEmpty()) {
                unpriced++;
            }
            if (priced != null) {
                total = total.plus(priced.total());
            }
            rows.add(new MenuRow(day, name, scaled, priced));
        }
        model.addAttribute("menu", rows);
        model.addAttribute("planned", planned);
        model.addAttribute("menuTotal", total);
        model.addAttribute("menuUnpriced", unpriced);
        model.addAttribute("servings", servings);
        Money menuTotal = total;
        kitchen.budget(me).ifPresent(b -> {
            Money limit = Money.ofKurus(b * 100L);
            model.addAttribute("budget", b);
            model.addAttribute("budgetPercent", (int) Math.min(100, Math.round(menuTotal.kurus() * 100.0 / limit.kurus())));
            model.addAttribute("budgetLeft", limit.minus(menuTotal));
            if (menuTotal.compareTo(limit) > 0) {
                model.addAttribute("budgetOver", menuTotal.minus(limit));
            }
        });

        List<Stamp> stamps = kitchen.cooked(me).stream().filter(c -> bySlug.containsKey(c.slug()))
                .map(c -> new Stamp(bySlug.get(c.slug()), c.times())).toList();
        model.addAttribute("stamps", stamps);
        model.addAttribute("cookedTotal", stamps.stream().mapToInt(Stamp::times).sum());
        model.addAttribute("badges", badges(stamps, lang, locale));

        model.addAttribute("favorites", kitchen.favorites(me).stream().filter(bySlug::containsKey)
                .map(s -> bySlug.get(s).scaledTo(servings)).map(r -> new Fav(r, price(r))).toList());
        return "mutfagim";
    }

    private List<Badge> badges(List<Stamp> stamps, Lang lang, Locale locale) {
        List<Badge> out = new ArrayList<>();
        for (int m : MILESTONES) {
            out.add(new Badge(messages.getMessage("kitchen.badge.count", new Object[] {m}, locale), stamps.size() >= m));
        }
        Map<String, Set<Goal>> tags = recipes.tagsBySlug();
        for (Goal g : Goal.values()) {
            boolean earned = stamps.stream().anyMatch(s -> tags.getOrDefault(s.recipe().slug(), Set.of()).contains(g));
            out.add(new Badge(messages.getMessage("kitchen.badge.goal", new Object[] {g.label(lang)}, locale), earned));
        }
        return out;
    }

    private PricingResult.Priced price(Recipe r) {
        return strategy.price(r.lines()) instanceof PricingResult.Priced p ? p : null;
    }

    private Recipe recipe(String slug) {
        return recipes.findBySlug(slug).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
    }

    private static String login(String back) {
        return "redirect:/giris?geri=" + java.net.URLEncoder.encode(back, java.nio.charset.StandardCharsets.UTF_8);
    }

    @PostMapping("/mutfak/favori/{slug}")
    public String favorite(@PathVariable String slug, @RequestParam(name = "geri", required = false) String back) {
        String to = Redirects.safe(back, "/tarif/" + slug);
        if (!user.loggedIn()) {
            return login(to);
        }
        kitchen.toggleFavorite(user.get().id(), recipe(slug).id());
        return "redirect:" + to;
    }

    @PostMapping("/mutfak/pisirdim/{slug}")
    public String cooked(@PathVariable String slug, @RequestParam(name = "geri", required = false) String back) {
        String to = Redirects.safe(back, "/tarif/" + slug);
        if (!user.loggedIn()) {
            return login(to);
        }
        kitchen.addCooked(user.get().id(), recipe(slug).id());
        return "redirect:" + to;
    }

    @PostMapping("/mutfak/menu/{slug}")
    public String addToMenu(@PathVariable String slug, @RequestParam("gun") int day,
            @RequestParam(name = "geri", required = false) String back) {
        String to = Redirects.safe(back, "/tarif/" + slug);
        if (!user.loggedIn()) {
            return login(to);
        }
        if (day < 1 || day > 7) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST);
        }
        kitchen.setMenuDay(user.get().id(), day, recipe(slug).id());
        return "redirect:" + to;
    }

    @PostMapping("/mutfak/menu/cikar/{day}")
    public String removeFromMenu(@PathVariable int day) {
        if (user.loggedIn()) {
            kitchen.clearMenuDay(user.get().id(), day);
        }
        return "redirect:/mutfagim";
    }

    /** Bütçe: 1 ile 100.000 lira arası. Boş ya da 0 gönderilirse bütçe kalkar. */
    @PostMapping("/mutfak/butce")
    public String budget(@RequestParam(name = "lira", required = false) Integer lira) {
        if (user.loggedIn()) {
            kitchen.setBudget(user.get().id(), lira == null || lira <= 0 ? null : Math.min(lira, 100_000));
        }
        return "redirect:/mutfagim";
    }

    /** Menüdeki bütün tarifleri kullanıcının kişi sayısıyla sepete koyar. */
    @PostMapping("/mutfak/menu/sepete")
    public String menuToCart() {
        if (!user.loggedIn()) {
            return login("/mutfagim");
        }
        int servings = user.get().defaultServings();
        kitchen.menu(user.get().id()).values().stream().distinct().forEach(slug -> cart.add(slug, servings));
        return "redirect:/sepet";
    }
}
