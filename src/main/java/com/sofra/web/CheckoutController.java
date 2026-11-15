package com.sofra.web;

import com.sofra.account.CurrentUser;
import com.sofra.cart.CartSession;
import com.sofra.domain.Lang;
import com.sofra.domain.Recipe;
import com.sofra.order.OrderRepository;
import com.sofra.order.OrderForm;
import com.sofra.pricing.CartPricingStrategy;
import com.sofra.pricing.PricingResult;
import java.time.Clock;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.server.ResponseStatusException;

/**
 * Demo sipariş. Ödeme yok; adres, telefon ve kart istenmez. Sipariş için giriş ve tek markette tam sepet gerekir.
 * Fiyat sunucuda yeniden hesaplanır: formdan gelen tutara güvenilmez.
 */
@Controller
public class CheckoutController {

    private final CurrentUser user;
    private final CartSession cart;
    private final CartContents contents;
    private final CartPricingStrategy strategy;
    private final OrderRepository orders;
    private final Clock clock;

    public CheckoutController(CurrentUser user, CartSession cart, CartContents contents, CartPricingStrategy strategy,
            OrderRepository orders, Clock clock) {
        this.user = user;
        this.cart = cart;
        this.contents = contents;
        this.strategy = strategy;
        this.orders = orders;
        this.clock = clock;
    }

    @GetMapping("/odeme")
    public String checkout(Locale locale, Model model) {
        String guard = guard();
        if (guard != null) {
            return guard;
        }
        return render(model, OrderForm.empty(), Map.of(), Lang.of(locale));
    }

    @PostMapping("/odeme")
    public String pay(@RequestParam Map<String, String> p, Locale locale, Model model) {
        Lang lang = Lang.of(locale);
        String guard = guard();
        if (guard != null) {
            return guard;
        }
        // Yalnız saat okunur. Formda başka alan yok; gelse de okunmaz ve saklanmaz.
        OrderForm form = new OrderForm(p.get("teslimat"));
        Map<String, String> errors = form.errors(LocalDateTime.now(clock));
        if (!errors.isEmpty()) {
            return render(model, form, errors, lang);
        }
        List<Recipe> inCart = contents.recipes(lang);
        if (!(ShoppingView.addCart(model, inCart, cart, strategy)
                instanceof PricingResult.Priced priced)) {
            return "redirect:/sepet";
        }
        long id = orders.place(user.get().id(), priced.chain().id(), new OrderRepository.Delivery(form.slot()),
                inCart, priced.lines());
        cart.clear();
        return "redirect:/siparis/" + id + "?yeni=1";
    }

    /** Giriş yoksa giriş sayfasına, sepet boşsa ya da tek markette tam değilse sepete gönderir. */
    private String guard() {
        if (!user.loggedIn()) {
            return "redirect:/giris?geri=/odeme";
        }
        List<Recipe> inCart = contents.recipes();
        if (inCart.isEmpty()) {
            return "redirect:/sepet";
        }
        return null;
    }

    private String render(Model model, OrderForm form, Map<String, String> errors, Lang lang) {
        List<Recipe> inCart = contents.recipes(lang);
        PricingResult result = ShoppingView.addCart(model, inCart, cart, strategy);
        if (!(result instanceof PricingResult.Priced)) {
            return "redirect:/sepet";
        }
        model.addAttribute("recipes", inCart);
        model.addAttribute("form", form);
        model.addAttribute("errors", errors);
        model.addAttribute("slots", OrderForm.slots(LocalDateTime.now(clock)));
        return "odeme";
    }

    @GetMapping("/siparis/{id}")
    public String order(@PathVariable long id, @RequestParam(name = "yeni", required = false) String fresh,
            Locale locale, Model model) {
        if (!user.loggedIn()) {
            return "redirect:/giris?geri=/hesap";
        }
        Lang lang = Lang.of(locale);
        var summary = orders.summary(id, user.get().id(), lang)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        model.addAttribute("order", summary);
        model.addAttribute("delivery", orders.delivery(id));
        model.addAttribute("items", orders.items(id, lang));
        model.addAttribute("fresh", fresh != null);
        return "siparis";
    }

    @PostMapping("/siparis/{id}/iptal")
    public String cancel(@PathVariable long id) {
        if (user.loggedIn()) {
            orders.cancel(id, user.get().id());
        }
        return "redirect:/siparis/" + id;
    }
}
