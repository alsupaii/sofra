package com.sofra.domain;

import java.util.Locale;

/**
 * Ekran dili (Samet 17.10: Ayarlar'da Türkçe / English). Türkçe varsayılandır.
 * Tarif içeriği veritabanında iki dilde durur; birim ve fiyat metinlerini domain sınıfları bu değere göre yazar.
 */
public enum Lang {
    TR, EN;

    public static final Locale TURKISH = Locale.forLanguageTag("tr");

    public static Lang of(Locale locale) {
        return locale != null && "en".equals(locale.getLanguage()) ? EN : TR;
    }

    /** Ayar değerinden: "en" -> EN, başka her şey -> TR. */
    public static Lang ofCode(String code) {
        return "en".equals(code) ? EN : TR;
    }

    public String code() {
        return this == EN ? "en" : "tr";
    }

    public Locale locale() {
        return this == EN ? Locale.ENGLISH : TURKISH;
    }
}
