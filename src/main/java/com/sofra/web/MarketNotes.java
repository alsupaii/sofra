package com.sofra.web;

import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.Product;
import com.sofra.domain.Recipe;
import com.sofra.domain.StoreChain;
import com.sofra.pricing.PricedLine;
import com.sofra.web.ExploreController.Card;
import java.util.Arrays;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Keşfet'teki "pazar defteri". Yalnız gerçek fiyat geçmişinden gelir, metin uydurmaz.
 * Örnek: somon dün 649,95 ₺/kg, bugün 499,95 ₺/kg ise "Bugün ucuzlayanlar"da %23 ile görünür.
 */
final class MarketNotes {

    /** Bütçe seçenekleri, lira. */
    static final int[] BUDGETS = {150, 300, 500};

    private MarketNotes() {
    }

    /** Bir önceki fiyatına göre ucuzlayan ürün ve onu kullanan ilk tarif. */
    record Drop(Product product, StoreChain chain, Money before, Money now, int percent, Recipe recipe) {
    }

    /** "300 ₺ altı: 12 tarif". */
    record Budget(int lira, long count) {
    }

    /** Tariflerde kullanılan ve ucuzlayan ürünler, en çok düşen önce. Aynı ürün aynı mağazada bir kez yazılır. */
    static List<Drop> drops(List<Card> cards, int limit) {
        Map<String, Drop> byKey = new LinkedHashMap<>();
        for (Card c : cards) {
            if (c.priced() == null) {
                continue;
            }
            for (PricedLine line : c.priced().lines()) {
                Offer o = line.offer();
                Money before = o.previousPrice();
                if (before == null || o.price().compareTo(before) >= 0) {
                    continue;
                }
                int percent = (int) Math.round((before.kurus() - o.price().kurus()) * 100.0 / before.kurus());
                byKey.putIfAbsent(o.product().id() + ":" + o.chain().id(),
                        new Drop(o.product(), o.chain(), before, o.price(), percent, c.recipe()));
            }
        }
        return byKey.values().stream()
                .sorted(Comparator.comparingInt(Drop::percent).reversed().thenComparing(d -> d.product().title()))
                .limit(limit).toList();
    }

    /** Toplamı bütçenin altında kalan tarif mi? Fiyatsız malzemesi olan tarif sayılmaz: toplamı eksik olur. */
    static boolean within(Card c, int lira) {
        return c.priced() != null && c.priced().missing().isEmpty() && c.priced().total().kurus() <= lira * 100L;
    }

    static List<Budget> budgets(List<Card> cards) {
        return Arrays.stream(BUDGETS).mapToObj(b -> new Budget(b, cards.stream().filter(c -> within(c, b)).count()))
                .filter(b -> b.count() > 0).toList();
    }

    /** Geçerli bütçe mi? Yalnız {@link #BUDGETS} içindeki değerler kabul edilir. */
    static boolean known(Integer lira) {
        return lira != null && Arrays.stream(BUDGETS).anyMatch(b -> b == lira);
    }
}
