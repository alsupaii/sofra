package com.sofra.pricing;

import com.sofra.domain.RecipeLine;
import com.sofra.domain.StoreChain;
import java.util.Optional;

/**
 * Her malzeme ayrı ayrı en ucuz mağazadan alınır. Toplam en düşük olur, ama alışveriş birkaç mağazaya bölünür.
 * Hangi satırın hangi mağazadan geldiği {@code PricedLine.offer().chain()} içinde yazar.
 */
public final class CheapestPerItemStrategy extends AbstractPricingStrategy {

    /** Gerçek bir mağaza değil: sonucun "karışık mağaza" olduğunu gösterir. */
    public static final StoreChain MIXED = new StoreChain(0, "en-ucuz", "En ucuz (mağaza karışık)");

    public CheapestPerItemStrategy(PriceSource source) {
        super(source);
    }

    @Override
    public StoreChain store() {
        return MIXED;
    }

    /** Tüm mağazaların teklifleri arasından en ucuzu. */
    @Override
    protected Optional<PricedLine> choose(RecipeLine line) {
        return cheapest(line, o -> true);
    }

    @Override
    public String displayName() {
        return MIXED.name();
    }
}
