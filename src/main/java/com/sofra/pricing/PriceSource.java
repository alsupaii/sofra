package com.sofra.pricing;

import com.sofra.domain.Offer;
import java.util.List;

/** Bir malzeme için market tekliflerini verir. Snapshot ve canlı uygulamalar bu arayüzü kullanır. */
public interface PriceSource {

    List<Offer> offersFor(long ingredientId);
}
