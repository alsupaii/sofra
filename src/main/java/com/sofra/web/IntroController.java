package com.sofra.web;

import com.sofra.account.CurrentUser;
import com.sofra.domain.Lang;
import com.sofra.domain.Recipe;
import com.sofra.recipe.Goal;
import com.sofra.recipe.RecipeRepository;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

/**
 * İlk açılışta 3 ekranlı tanıtım (Samet 16.10): "Acıktın mı?", "Sağlıklı mı olsun?", "Ne yapacağını bilmiyor musun?".
 * Samet 17.10: giriş yapılmadıysa her açılışta tanıtım gelir. Tanıtım çerezi oturum çerezidir (pencere kapanınca silinir);
 * kişi sayısı bir yıl kalır.
 */
@Controller
public class IntroController {

    static final String SEEN = "sofra_tanitim";
    static final String SERVINGS = "sofra_kisi";
    private static final int YEAR = 365 * 24 * 60 * 60;

    private final RecipeRepository recipes;
    private final CurrentUser user;

    public IntroController(RecipeRepository recipes, CurrentUser user) {
        this.recipes = recipes;
        this.user = user;
    }

    /** Masaüstü kısayolunun açtığı adres. Edge oturum çerezini tutsa bile girişsiz açılış tanıtımla başlar. */
    @GetMapping("/ac")
    public String open() {
        return user.loggedIn() ? "redirect:/" : "redirect:/tanitim";
    }

    /** Tanıtımın bir seçeneği ve örnek tabağı. hint: messages*.properties anahtarı. */
    public record GoalOption(Goal goal, String hint, Recipe example) {
    }

    @GetMapping("/tanitim")
    public String intro(Locale locale, Model model) {
        List<Recipe> all = recipes.findAll(Lang.of(locale));
        Map<String, Recipe> bySlug = all.stream().collect(Collectors.toMap(Recipe::slug, Function.identity()));
        model.addAttribute("recipeCount", all.size());
        model.addAttribute("hero", List.of(bySlug.get("etli-kuru-fasulye"), bySlug.get("sucuklu-pizza"),
                bySlug.get("firin-sutlac")));
        model.addAttribute("goals", List.of(
                new GoalOption(Goal.ETLI, "intro.hint.etli", bySlug.get("etli-kuru-fasulye")),
                new GoalOption(Goal.SAGLIKLI, "intro.hint.saglikli", bySlug.get("mercimek-corbasi")),
                new GoalOption(Goal.SPORCU, "intro.hint.sporcu", bySlug.get("bulgurlu-tavuk"))));
        return "tanitim";
    }

    /** Tanıtımı bitirir. atla: soruları cevaplamadan Keşfet'e geç. */
    @PostMapping("/tanitim")
    public String finish(@RequestParam(name = "hedef", required = false) String goal,
            @RequestParam(name = "kisi", required = false) Integer servings,
            @RequestParam(name = "atla", required = false) String skip, HttpServletResponse response) {
        response.addCookie(cookie(SEEN, "1", -1));
        if (skip != null) {
            return "redirect:/";
        }
        if (servings != null) {
            response.addCookie(cookie(SERVINGS, String.valueOf(Recipe.clampServings(servings)), YEAR));
        }
        return Goal.fromCode(goal == null ? "" : goal).map(g -> "redirect:/tarifler?hedef=" + g.code())
                .orElse("redirect:/");
    }

    /** Çerezdeki kişi sayısı; yoksa ya da bozuksa null. */
    static Integer servingsFrom(String cookieValue) {
        try {
            return cookieValue == null ? null : Recipe.clampServings(Integer.parseInt(cookieValue));
        } catch (NumberFormatException e) {
            return null;
        }
    }

    /** maxAge -1: oturum çerezi. */
    private static Cookie cookie(String name, String value, int maxAge) {
        Cookie c = new Cookie(name, value);
        c.setPath("/");
        c.setMaxAge(maxAge);
        c.setHttpOnly(true);
        c.setAttribute("SameSite", "Lax");
        return c;
    }
}
