package com.sofra.web;

import java.util.regex.Pattern;

/** Formdaki "geri" adresi yalnız uygulamanın kendi sayfalarından biri olabilir; başka siteye yönlendirme yapılmaz. */
final class Redirects {

    private static final Pattern SAFE = Pattern.compile("^/(sepet|odeme|hesap|tarifler|tarif/[a-z0-9-]+(\\?kisi=\\d{1,2})?)?$");

    private Redirects() {
    }

    static String safe(String back, String fallback) {
        return back != null && SAFE.matcher(back).matches() ? back : fallback;
    }
}
