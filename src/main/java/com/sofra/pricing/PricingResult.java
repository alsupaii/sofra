package com.sofra.pricing;

import com.sofra.domain.Money;
import com.sofra.domain.RecipeLine;
import com.sofra.domain.StoreChain;
import java.time.LocalDateTime;
import java.util.List;

public sealed interface PricingResult {

    /** Mağazada fiyatı bulunan satırlar. missing: mağazanın satmadığı malzemeler (toplama girmez). */
    record Priced(StoreChain chain, List<PricedLine> lines, Money total, LocalDateTime oldestPriceTime,
            List<RecipeLine> missing) implements PricingResult {

        public List<String> missingNames() {
            return missing.stream().map(l -> l.ingredient().name()).toList();
        }

        /**
         * Aynı ürünlerin bir önceki fiyatına göre toplam fark. Örnek: somon 649,95 ₺ iken 659,95 ₺ olduysa, 400 g için
         * +4,00 ₺. Geçmiş fiyatı olmayan satır farka girmez. Fark yoksa ya da geçmiş yoksa sıfır.
         */
        public Money priceChange() {
            return lines.stream().filter(l -> l.previousLineTotal() != null)
                    .map(l -> l.lineTotal().minus(l.previousLineTotal())).reduce(Money.ZERO, Money::plus);
        }

        /** Farkın karşılaştırıldığı en yeni eski tarih. Geçmiş yoksa null. */
        public LocalDateTime previousPriceTime() {
            return lines.stream().map(l -> l.offer().previousTime()).filter(java.util.Objects::nonNull)
                    .max(java.util.Comparator.naturalOrder()).orElse(null);
        }

        /** Toplamın kaç farklı mağazadan geldiği. Birden çoksa toplamın yanına tek mağaza adı yazılmaz. */
        public int storeCount() {
            return (int) lines.stream().map(l -> l.offer().chain().id()).distinct().count();
        }

        /** Toplamın tek mağazadan geldiği durumda o mağazanın adı (seçili mağaza değil, gerçekten alınan yer). */
        public String singleStoreName() {
            return storeCount() == 1 ? lines.get(0).offer().chain().name() : chain.name();
        }

        /** Toplamın geldiği mağazalar "A + B" olarak: seçili mağaza önce, gerisi ada göre. Tek mağazada tek ad. */
        public String storeLabel() {
            return joinStoreNames(chain.name(), lines.stream().map(l -> l.offer().chain().name()).toList());
        }

        /** Mağaza adlarını tekrarsız "A + B" yapar: {@code primary} listede varsa önce gelir, gerisi ada göre sıralanır. */
        public static String joinStoreNames(String primary, java.util.Collection<String> names) {
            java.util.List<String> rest = new java.util.ArrayList<>(new java.util.TreeSet<>(names));
            boolean hasPrimary = rest.remove(primary);
            if (hasPrimary) {
                rest.add(0, primary);
            }
            return String.join(" + ", rest);
        }
    }

    /** Alınacak malzemelerin hiçbiri mağazada yok. */
    record NotInStore(StoreChain chain, List<RecipeLine> missing) implements PricingResult {

        public List<String> missingNames() {
            return missing.stream().map(l -> l.ingredient().name()).toList();
        }
    }

    /** Alınacak malzeme yok (yalnız temel malzeme var ya da hepsi "evde var"). */
    record NothingToBuy() implements PricingResult {
    }
}
