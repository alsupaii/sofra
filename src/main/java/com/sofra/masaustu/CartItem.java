package com.sofra.masaustu;

import com.sofra.domain.Ingredient;
import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import java.util.List;
import java.util.Set;

/**
 * Sepetteki bir tarif: kişi sayısına göre ölçeklenmiş hali ve kullanıcının seçimleri.
 *
 * @param recipe ölçeklenmiş tarif (ör. 4 kişilik menemen)
 * @param excluded istenmeyen malzemeler (ör. soğan istemeyen kullanıcı): markete gitmez
 * @param bought normalde "evde var" sayılan ama kullanıcının evde olmadığını söylediği malzemeler
 *               (ör. zeytinyağı): bir paket alınır
 */
public record CartItem(Recipe recipe, Set<Long> excluded, Set<Long> bought) {

    /** Hiç işaretleme yapılmamış tarif. */
    public CartItem(Recipe recipe) {
        this(recipe, Set.of(), Set.of());
    }

    public CartItem {
        excluded = Set.copyOf(excluded);
        bought = Set.copyOf(bought);
    }

    /** Markete gidecek satırlar: çıkarılanlar düşer, "evde yok" denen temel malzemeler alınacaklara girer. */
    public List<RecipeLine> lines() {
        return recipe.lines().stream()
                .filter(l -> !excluded.contains(l.ingredient().id()))
                .map(l -> bought.contains(l.ingredient().id()) && l.atHome() ? toBuy(l) : l)
                .toList();
    }

    /**
     * Temel malzemeyi alınacak hale getirir: "temel" işareti kalkar, miktar en az bir paket aldıracak kadar olur.
     * Ortak fiyat hesabı (AbstractPricingStrategy) değişmez; yalnız satırın verisi değişir.
     */
    static RecipeLine toBuy(RecipeLine line) {
        Ingredient i = line.ingredient();
        return new RecipeLine(new Ingredient(i.id(), i.name(), false), line.quantities(), Math.max(line.usedAmount(), 0.001),
                line.extra());
    }

    @Override
    public String toString() {
        StringBuilder note = new StringBuilder();
        if (!excluded.isEmpty()) {
            note.append(" · ").append(excluded.size()).append(" malzeme çıkarıldı");
        }
        if (!bought.isEmpty()) {
            note.append(" · ").append(bought.size()).append(" temel malzeme alınacak");
        }
        return recipe.title() + " · " + recipe.servings() + " kişi" + note;
    }
}
