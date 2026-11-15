package com.sofra.pricing;

import com.sofra.domain.Money;
import com.sofra.domain.StoreChain;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Sepetin bir mağazaya düşen kısmı: kaç ürün, ne tutar. Karışık sepette kullanıcı kaç mağazaya gideceğini görür.
 * Web sitesi ve masaüstü aynı hesabı kullanır (konsey 10.11: aynı liste, iki yüz).
 */
public record StoreShare(StoreChain chain, int items, Money subtotal) {

    /** Mağazalara göre gruplar. Seçili mağaza (sonucun mağazası) her zaman ilk sıradadır, sonra ürün sayısına göre. */
    public static List<StoreShare> of(PricingResult.Priced priced) {
        Map<Long, StoreShare> byChain = new LinkedHashMap<>();
        for (PricedLine line : priced.lines()) {
            StoreChain chain = line.offer().chain();
            byChain.merge(chain.id(), new StoreShare(chain, 1, line.lineTotal()),
                    (a, b) -> new StoreShare(a.chain(), a.items() + 1, a.subtotal().plus(b.subtotal())));
        }
        List<StoreShare> shares = new ArrayList<>(byChain.values());
        shares.sort((a, b) -> {
            boolean aMain = a.chain().id() == priced.chain().id();
            boolean bMain = b.chain().id() == priced.chain().id();
            if (aMain != bMain) {
                return aMain ? -1 : 1;
            }
            return Integer.compare(b.items(), a.items());
        });
        return List.copyOf(shares);
    }

    /** Satırın seçili mağazadan değil, başka bir mağazadan geldiği durum. Arayüz "(A101)" etiketi gösterir. */
    public static boolean fromOtherStore(PricedLine line, StoreChain preferred) {
        return line.offer().chain().id() != preferred.id();
    }
}
