package com.sofra.web;

import com.sofra.account.AccountService;
import com.sofra.account.CurrentUser;
import com.sofra.account.User;
import com.sofra.account.UserRepository;
import com.sofra.domain.Lang;
import com.sofra.domain.Recipe;
import com.sofra.order.OrderRepository;
import jakarta.servlet.http.HttpServletRequest;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

/** Kayıt, giriş, çıkış ve hesap sayfası (siparişlerim ve varsayılan kişi sayısı). */
@Controller
public class AccountController {

    private final AccountService accounts;
    private final UserRepository users;
    private final CurrentUser current;
    private final OrderRepository orders;

    public AccountController(AccountService accounts, UserRepository users, CurrentUser current,
            OrderRepository orders) {
        this.accounts = accounts;
        this.users = users;
        this.current = current;
        this.orders = orders;
    }

    @GetMapping("/giris")
    public String loginPage(@RequestParam(name = "geri", required = false) String back, Model model) {
        if (current.loggedIn()) {
            return "redirect:" + Redirects.safe(back, "/hesap");
        }
        model.addAttribute("back", Redirects.safe(back, "/hesap"));
        model.addAttribute("email", "");
        return "giris";
    }

    @PostMapping("/giris")
    public String login(@RequestParam("eposta") String email, @RequestParam("sifre") String password,
            @RequestParam(name = "geri", required = false) String back, HttpServletRequest request, Model model) {
        Optional<User> user = accounts.login(email, password);
        if (user.isEmpty()) {
            model.addAttribute("back", Redirects.safe(back, "/hesap"));
            model.addAttribute("email", email);
            model.addAttribute("error", "error.login");
            return "giris";
        }
        signIn(user.get(), request);
        return "redirect:" + Redirects.safe(back, "/hesap");
    }

    @GetMapping("/kayit")
    public String registerPage(@RequestParam(name = "geri", required = false) String back, Model model) {
        model.addAttribute("back", Redirects.safe(back, "/hesap"));
        model.addAttribute("name", "");
        model.addAttribute("email", "");
        model.addAttribute("servings", 4);
        model.addAttribute("errors", Map.of());
        return "kayit";
    }

    @PostMapping("/kayit")
    public String register(@RequestParam("ad") String name, @RequestParam("eposta") String email,
            @RequestParam("sifre") String password, @RequestParam(name = "kisi", defaultValue = "4") int servings,
            @RequestParam(name = "geri", required = false) String back, HttpServletRequest request, Model model) {
        AccountService.Registration result = accounts.register(name, email, password, servings);
        if (result.user() == null) {
            model.addAttribute("back", Redirects.safe(back, "/hesap"));
            model.addAttribute("name", name);
            model.addAttribute("email", email);
            model.addAttribute("servings", Recipe.clampServings(servings));
            model.addAttribute("errors", result.errors());
            return "kayit";
        }
        signIn(result.user(), request);
        return "redirect:" + Redirects.safe(back, "/hesap");
    }

    /** Oturum kimliği girişte değişir: girişten önce ele geçirilmiş bir oturum kimliği işe yaramaz. Sepet korunur. */
    private void signIn(User user, HttpServletRequest request) {
        request.getSession(true);
        request.changeSessionId();
        current.set(user);
    }

    @PostMapping("/cikis")
    public String logout() {
        current.clear();
        return "redirect:/";
    }

    @GetMapping("/hesap")
    public String account(Locale locale, Model model) {
        if (!current.loggedIn()) {
            return "hesap-yok";
        }
        model.addAttribute("me", current.get());
        model.addAttribute("orders", orders.summaries(current.get().id(), Lang.of(locale)));
        return "hesap";
    }

    /** Hesabı ve siparişleri kalıcı olarak siler, oturumu kapatır. Geri alınamaz. */
    @PostMapping("/hesap/sil")
    public String deleteAccount(HttpServletRequest request) {
        if (current.loggedIn()) {
            users.delete(current.get().id());
            current.clear();
            var session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
        }
        return "redirect:/?hesap=silindi";
    }

    @PostMapping("/hesap/kisi")
    public String defaultServings(@RequestParam("kisi") int servings) {
        if (current.loggedIn()) {
            int clamped = Recipe.clampServings(servings);
            users.updateDefaultServings(current.get().id(), clamped);
            current.set(users.findById(current.get().id()).orElseThrow());
        }
        return "redirect:/hesap";
    }
}
