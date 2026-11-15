package com.sofra.pricing;

import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.RecipeLine;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.Objects;
import java.util.Optional;
import java.util.function.Predicate;

/**
 * Fiyatlamanın ortak akışı (şablon metot). Alt sınıflar yalnız tek bir kararı verir: bir malzeme satırını hangi
 * teklif karşılar? Örnek: {@link SingleStoreStrategy} yalnız bir mağazaya bakar, {@link CheapestPerItemStrategy}
 * her malzeme için en ucuz mağazayı seçer.
 */
public abstract class AbstractPricingStrategy implements CartPricingStrategy {

    /** Fiyatların kaynağı. Alt sınıflar okur, değiştiremez. */
    protected final PriceSource source;

    protected AbstractPricingStrategy(PriceSource source) {
        this.source = Objects.requireNonNull(source, "source");
    }

    /** Akış her stratejide aynı: evdekileri ayır, her satıra teklif seç, toplamı ve eksikleri yaz. */
    @Override
    public final PricingResult price(List<RecipeLine> lines) {
        List<RecipeLine> toBuy = lines.stream().filter(l -> !l.atHome()).toList();
        if (toBuy.isEmpty()) {
            return new PricingResult.NothingToBuy();
        }
        List<PricedLine> priced = new ArrayList<>();
        List<RecipeLine> missing = new ArrayList<>();
        Set<Long> usedChains = new LinkedHashSet<>();
        for (RecipeLine line : toBuy) {
            choose(line, Set.copyOf(usedChains)).ifPresentOrElse(p -> {
                priced.add(p);
                usedChains.add(p.offer().chain().id());
            }, () -> missing.add(line));
        }
        if (priced.isEmpty()) {
            return new PricingResult.NotInStore(store(), List.copyOf(missing));
        }
        Money total = priced.stream().map(PricedLine::lineTotal).reduce(Money.ZERO, Money::plus);
        LocalDateTime oldest = priced.stream().map(p -> p.offer().priceTime()).min(Comparator.naturalOrder())
                .orElseThrow();
        return new PricingResult.Priced(store(), List.copyOf(priced), total, oldest, List.copyOf(missing));
    }

    /** Bu satırı karşılayan teklif. Uygun teklif yoksa boş döner; satır "mağazada yok" listesine düşer. */
    protected abstract Optional<PricedLine> choose(RecipeLine line);

    /**
     * Önceki satırların gittiği mağazaları da bilen seçim. Varsayılan: bilgiyi kullanmaz.
     * Alt sınıf, kullanıcıyı fazladan mağazaya göndermemek için bunu ezebilir (aşırı yükleme + metot ezme).
     */
    protected Optional<PricedLine> choose(RecipeLine line, Set<Long> chainsAlreadyInBasket) {
        return choose(line);
    }

    /**
     * Filtreden geçen teklifler arasında bu satırı en ucuza karşılayanı seçer: paket fiyatı x gereken paket sayısı.
     * Eşitlikte küçük ürün numarası kazanır, sonuç her seferinde aynı olur.
     */
    protected Optional<PricedLine> cheapest(RecipeLine line, Predicate<Offer> filter) {
        return source.offersFor(line.ingredient().id()).stream()
                .filter(filter)
                .map(o -> PricedLine.of(line, o))
                .min(Comparator.comparing(PricedLine::lineTotal).thenComparingLong(p -> p.offer().product().id()));
    }

    /** Listede ve pencerede görünen ad. */
    public abstract String displayName();

    @Override
    public String toString() {
        return displayName();
    }
}
