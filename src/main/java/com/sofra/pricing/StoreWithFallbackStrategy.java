package com.sofra.pricing;

import com.sofra.domain.RecipeLine;
import com.sofra.domain.StoreChain;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;

/**
 * Önce seçili mağaza. Seçili mağazada olmayan malzeme başka bir mağazadan alınır
 * (Samet 10.11: "bu mağazada yok" demek yerine "(A101)" yazıp oradan sepete eklesin).
 * Konsey 10.11: sepette zaten ikinci bir mağaza varsa ve malzemeyi satıyorsa ona gidilir; yoksa en ucuz mağaza.
 * Böylece kullanıcı birkaç kuruş için üçüncü bir mağazaya gönderilmez.
 * Hangi satırın hangi mağazadan geldiği {@code PricedLine.offer().chain()} içinde yazar.
 * Hiçbir mağazada olmayan malzeme yine "mağazada yok" listesine düşer.
 */
public final class StoreWithFallbackStrategy extends AbstractPricingStrategy {

    private final StoreChain store;

    public StoreWithFallbackStrategy(PriceSource source, StoreChain store) {
        super(source);
        this.store = Objects.requireNonNull(store, "store");
    }

    @Override
    public StoreChain store() {
        return store;
    }

    /** Sepetteki diğer mağazaları bilmeden: önce seçili mağaza, sonra en ucuz başka mağaza. */
    @Override
    protected Optional<PricedLine> choose(RecipeLine line) {
        return choose(line, Set.of());
    }

    @Override
    protected Optional<PricedLine> choose(RecipeLine line, Set<Long> chainsAlreadyInBasket) {
        return cheapest(line, o -> o.chain().id() == store.id())
                .or(() -> cheapest(line, o -> o.chain().id() != store.id() && chainsAlreadyInBasket.contains(o.chain().id())))
                .or(() -> cheapest(line, o -> o.chain().id() != store.id()));
    }

    @Override
    public String displayName() {
        return store.name() + " (yoksa başka mağaza)";
    }
}
