package com.sofra.web;

import com.sofra.account.CurrentUser;
import com.sofra.cart.CartSession;
import com.sofra.domain.Lang;
import com.sofra.pricing.CartPricingStrategy;
import java.util.Locale;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.CookieValue;
import org.springframework.web.bind.annotation.ModelAttribute;

/** Her sayfaya dil, tema, altbilgi verisi (iletişim e-postası dahil), sepetteki tarif sayısı ve giriş yapan kullanıcıyı ekler. */
@ControllerAdvice(annotations = org.springframework.stereotype.Controller.class)
public class SiteModelAdvice {

    private final SiteInfo site;
    private final CartSession cart;
    private final CurrentUser user;
    private final CartPricingStrategy strategy;
    private final String contactEmail;

    public SiteModelAdvice(SiteInfo site, CartSession cart, CurrentUser user, CartPricingStrategy strategy,
            @Value("${sofra.contact-email}") String contactEmail) {
        this.site = site;
        this.cart = cart;
        this.user = user;
        this.strategy = strategy;
        this.contactEmail = contactEmail;
    }

    @ModelAttribute
    public void addFooter(Locale locale, @CookieValue(name = SettingsController.THEME, required = false) String theme,
            Model model) {
        model.addAttribute("lang", Lang.of(locale));
        model.addAttribute("theme", SettingsController.theme(theme));
        model.addAttribute("appVersion", site.version());
        model.addAttribute("footerPriceDate", site.priceDate());
        model.addAttribute("cartCount", cart.count());
        model.addAttribute("currentUser", user.get());
        model.addAttribute("storeName", strategy.store().name());
        model.addAttribute("contactEmail", contactEmail);
    }
}
