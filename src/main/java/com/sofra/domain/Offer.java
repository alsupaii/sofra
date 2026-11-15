package com.sofra.domain;

import java.time.LocalDateTime;

public record Offer(long ingredientId, Product product, StoreChain chain, Money price, LocalDateTime priceTime) {
}
