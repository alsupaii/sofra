package com.sofra.web;

import com.sofra.cart.CartLines;
import com.sofra.cart.CartSession;
import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import com.sofra.pricing.CartPricingStrategy;
import com.sofra.pricing.PricedLine;
import com.sofra.pricing.PricingResult;
import com.sofra.pricing.StoreShare;
import com.sofra.domain.StoreChain;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.ui.Model;

/**
 * Tarif ve sepet sayfasındaki alışveriş listesi. Her satırın yanında "Evde var" ve miktar düğmeleri durur.
 * Temel malzeme (tuz, su) listeye girmez; "Evde olması beklenenler" altında yazar.
 */
public final class ShoppingView {

    /**
     * Listedeki bir satır. priced null ise fiyat yok: evde var ya da mağazada yok.
     *
     * @param missing mağaza bu malzemeyi satmıyor
     * @param sharedWith sepette bu malzemeyi kullanan öteki tarifler (miktarlar toplanır, bir kez alınır)
     * @param otherStore satır seçili mağazadan değil, bu mağazadan geliyor (ör. "A101"); değilse null
     */
    public record Item(RecipeLine line, PricedLine priced, boolean home, boolean missing, List<String> sharedWith,
            String otherStore) {

        public long id() {
            return line.ingredient().id();
        }

        public boolean canLess() {
            return line.extra() > 0;
        }

        public boolean canMore() {
            return line.extra() < CartSession.MAX_EXTRA;
        }

        Item sharedWith(List<String> others) {
            return new Item(line, priced, home, missing, List.copyOf(others), otherStore);
        }
    }

    /** Sepette bir tarif ve onun malzemeleri. Oka dokununca açılır. */
    public record Group(Recipe recipe, List<Item> items, List<RecipeLine> pantry) {
    }

    private ShoppingView() {
    }

    /** Tarif sayfası: tek tarifin satırları. */
    static PricingResult addTo(Model model, List<RecipeLine> lines, CartSession cart, CartPricingStrategy strategy) {
        PricingResult result = price(model, lines, cart, strategy);
        model.addAttribute("items", items(lines, cart, result));
        model.addAttribute("pantry", lines.stream().filter(RecipeLine::atHome).toList());
        return result;
    }

    /**
     * Sepet ve ödeme: aynı malzeme iki tarifte geçerse miktarlar toplanır, tek satır fiyatlanır.
     * groups: her tarifin kendi malzemeleri; ortak malzeme iki tarifte de toplam miktarla görünür.
     */
    static PricingResult addCart(Model model, List<Recipe> recipes, CartSession cart, CartPricingStrategy strategy) {
        List<RecipeLine> merged = CartLines.merge(recipes);
        PricingResult result = price(model, merged, cart, strategy);
        Map<Long, Item> byId = items(merged, cart, result).stream()
                .collect(Collectors.toMap(Item::id, Function.identity(), (a, b) -> a, LinkedHashMap::new));
        Map<Long, List<String>> users = new LinkedHashMap<>();
        for (Recipe r : recipes) {
            r.lines().stream().filter(l -> !l.atHome())
                    .forEach(l -> users.computeIfAbsent(l.ingredient().id(), k -> new java.util.ArrayList<>()).add(r.title()));
        }
        model.addAttribute("groups", recipes.stream().map(r -> new Group(r, r.lines().stream()
                .filter(l -> !l.atHome())
                .map(l -> byId.get(l.ingredient().id()))
                .filter(Objects::nonNull)
                .map(it -> it.sharedWith(users.get(it.id()).stream().filter(t -> !t.equals(r.title())).toList()))
                .toList(), r.lines().stream().filter(RecipeLine::atHome).toList())).toList());
        model.addAttribute("items", List.copyOf(byId.values()));
        return result;
    }

    private static PricingResult price(Model model, List<RecipeLine> lines, CartSession cart,
            CartPricingStrategy strategy) {
        Set<Long> home = cart.atHome();
        List<RecipeLine> buy = cart.withExtras(lines.stream().filter(l -> !l.atHome()).toList());
        PricingResult result = strategy.price(buy.stream().filter(l -> !home.contains(l.ingredient().id())).toList());
        PricingView.addTo(model, result);
        return result;
    }

    private static List<Item> items(List<RecipeLine> lines, CartSession cart, PricingResult result) {
        Set<Long> home = cart.atHome();
        Set<Long> missing = PricingView.missingIds(result);
        Map<Long, PricedLine> byIngredient = PricingView.pricedByIngredient(result);
        StoreChain preferred = result instanceof PricingResult.Priced p ? p.chain() : null;
        return cart.withExtras(lines.stream().filter(l -> !l.atHome()).toList()).stream()
                .map(l -> {
                    PricedLine priced = byIngredient.get(l.ingredient().id());
                    String other = priced != null && preferred != null && StoreShare.fromOtherStore(priced, preferred)
                            ? priced.offer().chain().name() : null;
                    return new Item(l, priced, home.contains(l.ingredient().id()), missing.contains(l.ingredient().id()),
                            List.of(), other);
                })
                .toList();
    }
}
