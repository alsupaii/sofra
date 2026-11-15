package com.sofra.web;

import com.sofra.account.CurrentUser;
import com.sofra.account.UserRepository;
import com.sofra.domain.Lang;
import com.sofra.domain.Recipe;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.CookieValue;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.LocaleResolver;

/**
 * Ayarlar (Samet 17.10): dil, tema, varsayılan kişi sayısı, ses ve tanıtımı yeniden göster.
 * Dil ve tema çerezde durur, bir yıl kalır. Kişi sayısı giriş varsa hesaba da yazılır.
 * Ses tercihi tarayıcıda durur (sofra.js); bu sayfa yalnız düğmesini gösterir.
 */
@Controller
public class SettingsController {

    static final String LANG = "sofra_dil";
    static final String THEME = "sofra_tema";
    /** Tema: sistem = cihazın açık/koyu ayarını izler. */
    static final List<String> THEMES = List.of("sistem", "acik", "koyu");
    private static final int YEAR = 365 * 24 * 60 * 60;

    private final LocaleResolver locales;
    private final CurrentUser user;
    private final UserRepository users;

    public SettingsController(LocaleResolver locales, CurrentUser user, UserRepository users) {
        this.locales = locales;
        this.user = user;
        this.users = users;
    }

    /** Geçersiz ya da eksik çerez değeri "sistem" sayılır. */
    static String theme(String cookie) {
        return cookie != null && THEMES.contains(cookie) ? cookie : "sistem";
    }

    @GetMapping("/ayarlar")
    public String settings(@CookieValue(name = IntroController.SERVINGS, required = false) String servingsCookie,
            Model model) {
        Integer preferred = IntroController.servingsFrom(servingsCookie);
        int servings = user.loggedIn() ? user.get().defaultServings() : preferred != null ? preferred : 2;
        model.addAttribute("servings", servings);
        model.addAttribute("themes", THEMES);
        model.addAttribute("min", Recipe.MIN_SERVINGS);
        model.addAttribute("max", Recipe.MAX_SERVINGS);
        return "ayarlar";
    }

    @PostMapping("/ayarlar/dil")
    public String language(@RequestParam("dil") String code, HttpServletRequest request,
            HttpServletResponse response) {
        locales.setLocale(request, response, Lang.ofCode(code).locale());
        return "redirect:/ayarlar";
    }

    @PostMapping("/ayarlar/tema")
    public String theme(@RequestParam("tema") String theme, HttpServletResponse response) {
        response.addCookie(cookie(THEME, theme(theme)));
        return "redirect:/ayarlar";
    }

    @PostMapping("/ayarlar/kisi")
    public String servings(@RequestParam("kisi") int servings, HttpServletResponse response) {
        int clamped = Recipe.clampServings(servings);
        response.addCookie(cookie(IntroController.SERVINGS, String.valueOf(clamped)));
        if (user.loggedIn()) {
            users.updateDefaultServings(user.get().id(), clamped);
            user.set(users.findById(user.get().id()).orElseThrow());
        }
        return "redirect:/ayarlar";
    }

    private static Cookie cookie(String name, String value) {
        Cookie c = new Cookie(name, value);
        c.setPath("/");
        c.setMaxAge(YEAR);
        c.setHttpOnly(true);
        c.setAttribute("SameSite", "Lax");
        return c;
    }
}
