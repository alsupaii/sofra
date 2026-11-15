package com.sofra.masaustu;

import com.sofra.domain.RecipeLine;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Masaüstü sepeti. Liste dışarıdan değiştirilemez (kapsülleme): ekleme ve çıkarma yalnız bu sınıfın metotlarıyla olur.
 * Aynı malzeme iki tarifte geçerse tek satır olur, miktarlar toplanır: iki tarife bir paket yetiyorsa bir paket alınır.
 */
public class ShoppingCart {

    private final List<CartItem> items = new ArrayList<>();

    public void add(CartItem item) {
        items.add(item);
    }

    public void remove(int index) {
        if (index >= 0 && index < items.size()) {
            items.remove(index);
        }
    }

    public void clear() {
        items.clear();
    }

    public boolean isEmpty() {
        return items.isEmpty();
    }

    public List<CartItem> getItems() {
        return Collections.unmodifiableList(items);
    }

    /** Tüm tariflerin satırları, malzemeye göre birleşmiş. */
    public List<RecipeLine> lines() {
        Map<Long, RecipeLine> byIngredient = new LinkedHashMap<>();
        for (CartItem item : items) {
            for (RecipeLine line : item.lines()) {
                byIngredient.merge(line.ingredient().id(), line, RecipeLine::combine);
            }
        }
        return List.copyOf(byIngredient.values());
    }
}
