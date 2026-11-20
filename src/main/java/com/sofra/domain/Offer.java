package com.sofra.domain;

import java.time.LocalDateTime;

/**
 * Bir ürünün bir mağazadaki en yeni fiyatı.
 *
 * @param previousPrice aynı ürünün aynı mağazadaki bir önceki fiyatı; geçmiş yoksa null
 * @param previousTime  o önceki fiyatın tarihi; geçmiş yoksa null
 */
public record Offer(long ingredientId, Product product, StoreChain chain, Money price, LocalDateTime priceTime,
        Money previousPrice, LocalDateTime previousTime) {

    public Offer(long ingredientId, Product product, StoreChain chain, Money price, LocalDateTime priceTime) {
        this(ingredientId, product, chain, price, priceTime, null, null);
    }
}
