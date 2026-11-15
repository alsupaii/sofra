package com.sofra.pricing;

import com.sofra.domain.RecipeLine;
import com.sofra.domain.StoreChain;
import java.util.Objects;
import java.util.Optional;

/**
 * Uygulama tek mağazanın programına girer (Samet 16.10): fiyat yalnız o mağazadan gelir.
 * Mağazanın satmadığı malzeme "mağazada yok" listesine düşer; kalan malzemeler yine fiyatlanır.
 */
public final class SingleStoreStrategy extends AbstractPricingStrategy {

    private final StoreChain store;

    public SingleStoreStrategy(PriceSource source, StoreChain store) {
        super(source);
        this.store = Objects.requireNonNull(store, "store");
    }

    @Override
    public StoreChain store() {
        return store;
    }

    /** Yalnız bu mağazanın teklifleri arasından en ucuzu. */
    @Override
    protected Optional<PricedLine> choose(RecipeLine line) {
        return cheapest(line, o -> o.chain().id() == store.id());
    }

    @Override
    public String displayName() {
        return store.name();
    }
}
