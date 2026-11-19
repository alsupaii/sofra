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
