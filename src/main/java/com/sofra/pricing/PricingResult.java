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
