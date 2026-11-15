package com.sofra.pricing;

import com.sofra.domain.RecipeLine;
import com.sofra.domain.StoreChain;
import java.util.List;

public interface CartPricingStrategy {

    PricingResult price(List<RecipeLine> lines);

    /** Fiyatların geldiği mağaza. */
    StoreChain store();
}
