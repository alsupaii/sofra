package com.sofra.domain;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * Tarifin bir malzeme satırı.
 *
 * @param quantities tarifte yazan miktarlar; sepette iki tarif birleşince birden çok birim olabilir
 * @param usedAmount alınacak miktar, ürün paketiyle aynı birimde (g, ml ya da adet). 0 = evde var sayılır.
 * @param extra kullanıcının istediği fazla: paketli üründe paket, tartılan üründe 100 g
 */
public record RecipeLine(Ingredient ingredient, List<Quantity> quantities, double usedAmount, int extra) {

    /** Ölçüler yaklaşık: paketi %5'ten az aşan miktar için ikinci paket alınmaz. */
    private static final double TOLERANCE = 0.05;

    public RecipeLine {
        quantities = List.copyOf(quantities);
        extra = Math.max(0, extra);
    }

    public RecipeLine(Ingredient ingredient, List<Quantity> quantities, double usedAmount) {
        this(ingredient, quantities, usedAmount, 0);
    }

    /** Aynı satır, kullanıcının istediği fazla ile. Örnek: tarif 1 paket ister, withExtra(1) ile 2 paket alınır. */
    public RecipeLine withExtra(int extra) {
        return new RecipeLine(ingredient, quantities, usedAmount, extra);
    }

    /**
     * Evde var sayılır, fiyatlanmaz: temel malzeme (tuz, su...) ya da bu tarifte alınacak miktar 0.
     * Örnek: sütlaçta 180 g şeker alınır, pizzadaki 1 çay kaşığı şeker evde var sayılır.
     */
    public boolean atHome() {
        return ingredient.staple() || usedAmount <= 0;
    }

    public String quantityText() {
        return quantityText(Lang.TR);
    }

    public String quantityText(Lang lang) {
        return quantities.stream().map(q -> q.text(lang)).collect(Collectors.joining(" + "));
    }

    /** Bu paketten kaç tane alınmalı: tarifin istediği (en az 1) + kullanıcının fazlası. */
    public int packagesFor(Product product) {
        double pack = product.packAmount();
        if (usedAmount <= 0 || pack <= 0) {
            return 1 + extra;
        }
        return (int) Math.max(1, Math.ceil(usedAmount / pack - TOLERANCE)) + extra;
    }

    public RecipeLine scaled(double factor) {
        return new RecipeLine(ingredient, quantities.stream().map(q -> q.times(factor)).toList(), usedAmount * factor, extra);
    }

    /** Aynı malzemenin iki satırı: aynı birimler toplanır, farklı birimler yan yana kalır. */
    public RecipeLine combine(RecipeLine other) {
        List<Quantity> merged = new ArrayList<>(quantities);
        for (Quantity q : other.quantities) {
            int i = indexOfUnit(merged, q.unit());
            if (i >= 0) {
                merged.set(i, merged.get(i).plus(q));
            } else {
                merged.add(q);
            }
        }
        return new RecipeLine(ingredient, merged, usedAmount + other.usedAmount, extra + other.extra);
    }

    private static int indexOfUnit(List<Quantity> list, String unit) {
        for (int i = 0; i < list.size(); i++) {
            if (list.get(i).unit().equals(unit)) {
                return i;
            }
        }
        return -1;
    }
}
