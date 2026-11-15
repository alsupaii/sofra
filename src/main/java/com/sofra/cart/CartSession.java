package com.sofra.cart;

import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import java.io.Serializable;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.springframework.stereotype.Component;
import org.springframework.web.context.annotation.SessionScope;

/**
 * Oturumdaki sepet: tarif adresi -> kişi sayısı, "evde var" denen malzemeler ve malzeme başına fazla.
 * Evde var ve fazla malzemeye bağlıdır: tarif sayfasında da sepette de aynı kalır. Aynı tarif iki kez eklenmez.
 */
@Component
@SessionScope
public class CartSession implements Serializable {

    /** Bir malzemeden en çok bu kadar fazla alınır. */
    public static final int MAX_EXTRA = 9;

    private final Map<String, Integer> servingsBySlug = new LinkedHashMap<>();
    private final Set<Long> atHome = new LinkedHashSet<>();
    private final Map<Long, Integer> extraByIngredient = new LinkedHashMap<>();

    /** Tarif zaten sepetteyse yalnız kişi sayısı güncellenir. */
    public void add(String slug, int servings) {
        servingsBySlug.put(slug, Recipe.clampServings(servings));
    }

    public void remove(String slug) {
        servingsBySlug.remove(slug);
    }

    /** Sepetteki tarifler ve kişi sayıları, eklenme sırasıyla. */
    public Map<String, Integer> items() {
        return new LinkedHashMap<>(servingsBySlug);
    }

    public int count() {
        return servingsBySlug.size();
    }

    /** Kullanıcı bu malzemenin evde olduğunu söyledi: listeden düşer. */
    public void markAtHome(long ingredientId) {
        atHome.add(ingredientId);
    }

    public void undoAtHome(long ingredientId) {
        atHome.remove(ingredientId);
    }

    public Set<Long> atHome() {
        return Set.copyOf(atHome);
    }

    /** Fazlayı bir artırır (+1) ya da azaltır (-1). 0 ile MAX_EXTRA arasında kalır. */
    public void changeExtra(long ingredientId, int delta) {
        int value = Math.max(0, Math.min(MAX_EXTRA, extraByIngredient.getOrDefault(ingredientId, 0) + delta));
        if (value == 0) {
            extraByIngredient.remove(ingredientId);
        } else {
            extraByIngredient.put(ingredientId, value);
        }
    }

    /** Satırlara kullanıcının fazlasını uygular. */
    public List<RecipeLine> withExtras(List<RecipeLine> lines) {
        return lines.stream().map(l -> l.withExtra(extraByIngredient.getOrDefault(l.ingredient().id(), 0))).toList();
    }

    /** Sipariş verildikten sonra sepet boşalır. */
    public void clear() {
        servingsBySlug.clear();
        atHome.clear();
        extraByIngredient.clear();
    }
}
