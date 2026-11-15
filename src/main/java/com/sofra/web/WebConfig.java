package com.sofra.web;

import com.sofra.domain.Lang;
import java.time.Duration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.LocaleResolver;
import org.springframework.web.servlet.i18n.CookieLocaleResolver;

/** Ekran dili çerezde durur (Ayarlar > Dil). Çerez yoksa Türkçe; tarayıcının dili dikkate alınmaz. */
@Configuration
public class WebConfig {

    @Bean
    public LocaleResolver localeResolver() {
        CookieLocaleResolver resolver = new CookieLocaleResolver(SettingsController.LANG);
        resolver.setDefaultLocale(Lang.TURKISH);
        resolver.setDefaultLocaleFunction(request -> Lang.TURKISH);
        resolver.setCookieMaxAge(Duration.ofDays(365));
        resolver.setCookieHttpOnly(true);
        resolver.setCookieSameSite("Lax");
        return resolver;
    }
}
