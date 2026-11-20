package com.sofra.pricing;

import com.sofra.domain.Lang;
import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.RecipeLine;

/**
 * Bir malzemenin bir marketteki fiyatı.
 * Paketli ürün: yarım paket satılmaz, fiyat = paket fiyatı x paket sayısı.
 * Tartılan ürün (dökme sebze): fiyat = tartılan gram x kilo fiyatı. Gram 10'a yuvarlanır, en az 10 g.
 * Kullanıcının fazlası: paketli üründe her biri 1 paket, tartılan üründe 100 g.
 *
 * @param packages paket sayısı; tartılan üründe 0
 */
public record PricedLine(RecipeLine line, Offer offer, int packages, Money lineTotal) {

    public static PricedLine of(RecipeLine line, Offer offer) {
        var product = offer.product();
        if (weighed(line, offer)) {
            return new PricedLine(line, offer, 0, weighedTotal(line, offer, offer.price()));
        }
        int packages = line.packagesFor(product);
        return new PricedLine(line, offer, packages, offer.price().times(packages));
    }

    private static boolean weighed(RecipeLine line, Offer offer) {
        var product = offer.product();
        return product.soldByWeight() && line.usedAmount() > 0 && product.packAmount() > 0;
    }

    private static Money weighedTotal(RecipeLine line, Offer offer, Money pricePerPack) {
        return Money.ofKurus(Math.round(pricePerPack.kurus() * weighedGrams(line) / offer.product().packAmount()));
    }

    /** Aynı miktar, ürünün bir önceki fiyatıyla. Geçmiş fiyat yoksa null. */
    public Money previousLineTotal() {
        Money before = offer.previousPrice();
        if (before == null) {
            return null;
        }
        return weighed() ? weighedTotal(line, offer, before) : before.times(packages);
    }

    /** Tartılan üründe her "fazla" 100 g ekler. */
    public static final int EXTRA_GRAMS = 100;

    private static long weighedGrams(RecipeLine line) {
        return Math.max(10, Math.round(line.usedAmount() / 10) * 10) + (long) EXTRA_GRAMS * line.extra();
    }

    public boolean weighed() {
        return packages == 0;
    }

    /** Satırı açınca sayacın yanında yazan miktar: "3 paket" ya da "340 g". */
    public String amountText() {
        return amountText(Lang.TR);
    }

    public String amountText(Lang lang) {
        return weighed() ? weighedGrams(line) + " g" : packs(packages, lang);
    }

    /** Örnek: "400 g paket x2, 2⅔ su bardağı kullanılır" ya da "tartıyla 240 g, 2 adet kullanılır". */
    public String packText() {
        return packText(Lang.TR);
    }

    /** İngilizce örnek: "400 g pack x2, 2⅔ cups used" ya da "weighed 240 g, 2 pcs used". */
    public String packText(Lang lang) {
        boolean en = lang == Lang.EN;
        String used = ", " + line.quantityText(lang) + (en ? " used" : " kullanılır");
        if (weighed()) {
            String more = line.extra() > 0 ? " (" + EXTRA_GRAMS * line.extra() + (en ? " g extra)" : " g fazla)") : "";
            return (en ? "weighed " : "tartıyla ") + weighedGrams(line) + " g" + more + used;
        }
        return offer.product().prettyPack() + (en ? " pack" : " paket") + multiplier(lang) + used;
    }

    /** Tarif sayfasındaki alışveriş satırı: ürün adı + ne kadar alınır. Ürün adı mağazanın verisidir, çevrilmez. */
    public String buyText() {
        return buyText(Lang.TR);
    }

    public String buyText(Lang lang) {
        if (weighed()) {
            return offer.product().displayTitle() + ", " + packText(lang);
        }
        return offer.product().title() + multiplier(lang) + ", " + line.quantityText(lang)
                + (lang == Lang.EN ? " used" : " kullanılır");
    }

    /** Siparişte saklanan Türkçe miktarı ("3 paket") seçili dilde yazar. Gram olduğu gibi kalır. */
    public static String amountText(String stored, Lang lang) {
        if (lang == Lang.EN && stored != null && stored.endsWith(" paket")) {
            return packs(Integer.parseInt(stored.substring(0, stored.indexOf(' '))), lang);
        }
        return stored;
    }

    private static String packs(int n, Lang lang) {
        if (lang == Lang.EN) {
            return n + (n == 1 ? " pack" : " packs");
        }
        return n + " paket";
    }

    private String multiplier(Lang lang) {
        String more = line.extra() > 0 ? " (" + line.extra() + (lang == Lang.EN ? " extra)" : " fazla)") : "";
        return (packages > 1 ? " x" + packages : "") + more;
    }
}
