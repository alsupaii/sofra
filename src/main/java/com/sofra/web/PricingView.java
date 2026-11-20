package com.sofra.web;

import com.sofra.pricing.PricedLine;
import com.sofra.pricing.PricingResult;
import com.sofra.pricing.StoreShare;
import java.util.Map;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.ui.Model;

/** Fiyat sonucunu tarif ve sepet sayfaları için modele koyar. Aynı adlar iki sayfada da kullanılır. */
final class PricingView {

    private PricingView() {
    }

    static void addTo(Model model, PricingResult result) {
        switch (result) {
            case PricingResult.Priced priced -> {
                model.addAttribute("priced", priced);
                model.addAttribute("priceDate", SiteInfo.DATE.format(priced.oldestPriceTime()));
                model.addAttribute("shares", StoreShare.of(priced));
                if (priced.priceChange().kurus() != 0) {
                    model.addAttribute("priceChange", priced.priceChange());
                    model.addAttribute("changeDate", SiteInfo.DATE.format(priced.previousPriceTime()));
                }
            }
            case PricingResult.NotInStore none -> model.addAttribute("notInStore", none);
            case PricingResult.NothingToBuy ignored -> model.addAttribute("nothingToBuy", true);
        }
    }

    static Map<Long, PricedLine> pricedByIngredient(PricingResult result) {
        if (result instanceof PricingResult.Priced priced) {
            return priced.lines().stream()
                    .collect(Collectors.toMap(p -> p.line().ingredient().id(), Function.identity()));
        }
        return Map.of();
    }

    /** Mağazanın satmadığı malzemelerin id'leri. */
    static Set<Long> missingIds(PricingResult result) {
        var missing = switch (result) {
            case PricingResult.Priced priced -> priced.missing();
            case PricingResult.NotInStore none -> none.missing();
            case PricingResult.NothingToBuy ignored -> java.util.List.<com.sofra.domain.RecipeLine>of();
        };
        return missing.stream().map(l -> l.ingredient().id()).collect(Collectors.toSet());
    }
}
