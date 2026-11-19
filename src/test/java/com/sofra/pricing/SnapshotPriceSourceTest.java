package com.sofra.pricing;

import static org.assertj.core.api.Assertions.assertThat;

import com.sofra.IntegrationTest;
import com.sofra.cart.CartLines;
import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.Recipe;
import com.sofra.recipe.RecipeRepository;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

class SnapshotPriceSourceTest extends IntegrationTest {

    @Autowired
    RecipeRepository recipes;
    @Autowired
    SnapshotPriceSource source;
    @Autowired
    CartPricingStrategy strategy;
    @Autowired
    org.springframework.jdbc.core.JdbcTemplate jdbc;

    Recipe recipe(String slug) {
        return recipes.findBySlug(slug).orElseThrow();
    }

    @Test
    void recipeLoadsWithTurkishCharactersIntact() {
        Recipe r = recipe("etli-kuru-fasulye");
        assertThat(r.title()).isEqualTo("Etli kuru fasulye");
        assertThat(r.cookMinutes()).isEqualTo(80);
        assertThat(r.servings()).isEqualTo(6);
        assertThat(r.steps()).hasSize(8);
        assertThat(r.steps().get(0)).isEqualTo("Fasulyeyi bir gece önceden suda beklet.");
        assertThat(r.lines()).hasSize(9);
        assertThat(r.lines().get(1).ingredient().name()).isEqualTo("Soğan");
        assertThat(r.lines().get(8).ingredient().staple()).isTrue();
    }

    @Test
    void findAllReturnsAllRecipesInOrder() {
        assertThat(recipes.findAll()).hasSize(58).extracting(Recipe::slug).startsWith("etli-kuru-fasulye",
                "etsiz-kuru-fasulye", "mercimek-corbasi", "menemen", "sehriyeli-pirinc-pilavi", "tavuk-sote", "firin-sutlac",
                "zencefilli-soya-soslu-tavuk", "kavurmali-pizza", "sucuklu-pizza", "tavuklu-pizza", "sebzeli-pizza", "ramen",
                "bulgurlu-tavuk", "protein-dolu-puding", "fit-nugget");
    }

    @Test
    void unknownSlugIsEmpty() {
        assertThat(recipes.findBySlug("yok")).isEmpty();
    }

    @Test
    void offersKeepTurkishChainNames() {
        long beanId = recipe("etli-kuru-fasulye").lines().get(0).ingredient().id();
        List<String> chainNames = source.offersFor(beanId).stream().map(o -> o.chain().name()).toList();
        assertThat(chainNames).contains("Migros", "BİM", "ŞOK");
    }

    @Test
    void everyOfferHasPositivePriceAndDate() {
        for (Recipe r : recipes.findAll()) {
            for (var line : r.lines()) {
                if (line.ingredient().staple()) {
                    continue;
                }
                for (Offer offer : source.offersFor(line.ingredient().id())) {
                    assertThat(offer.price().kurus()).isPositive();
                    assertThat(offer.priceTime().getYear()).isEqualTo(2026);
                }
            }
        }
    }

    @Test
    @org.springframework.transaction.annotation.Transactional
    void onlyTheLatestSnapshotPerProductAndChainIsOffered() {
        long beanId = recipe("etli-kuru-fasulye").lines().get(0).ingredient().id();
        Offer migros = source.offersFor(beanId).stream().filter(o -> o.chain().code().equals("migros")).findFirst()
                .orElseThrow();
        jdbc.update("INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, index_time) "
                + "VALUES (?, ?, 'Eski şube', 1000, '2026-01-01 08:00:00')", migros.product().id(), migros.chain().id());
        jdbc.update("INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, index_time) "
                + "VALUES (?, ?, 'Yeni şube', 9999, '2026-12-01 08:00:00')", migros.product().id(), migros.chain().id());

        List<Offer> after = source.offersFor(beanId).stream().filter(o -> o.chain().code().equals("migros")).toList();

        assertThat(after).hasSize(1);
        assertThat(after.get(0).price()).isEqualTo(Money.ofKurus(9999));
    }

    @Test
    void ingredientsTheSelectedStoreSellsArePricedThere() {
        var result = (PricingResult.Priced) strategy.price(CartLines.merge(List.of(recipe("etsiz-kuru-fasulye"))));
        assertThat(result.chain().name()).isEqualTo("CarrefourSA");
        assertThat(result.lines()).allMatch(l -> l.offer().chain().code().equals("carrefour"));
        assertThat(result.missing()).isEmpty();
        assertThat(result.total()).isEqualTo(Money.ofKurus(29809));
    }

    @Test
    void meatTheStoreDoesNotSellIsBoughtFromTarimKrediAndNothingIsMissing() {
        // Konsey 10.11, madde 2: seçili mağazada olmayan malzeme başka mağazadan fiyatlanır. Dana kuşbaşı yalnız
        // Tarım Kredi'de var (V2: ürün 0I1A, 260,00 TL); eskiden "mağazada yok" listesine düşerdi.
        var result = (PricingResult.Priced) strategy.price(CartLines.merge(List.of(recipe("etli-kuru-fasulye"))));
        assertThat(result.missingNames()).isEmpty();
        assertThat(result.lines()).hasSize(5);
        var meat = result.lines().stream().filter(l -> l.line().ingredient().name().equals("Dana kuşbaşı")).findFirst()
                .orElseThrow();
        assertThat(meat.offer().chain().code()).isEqualTo("tarim_kredi");
        assertThat(meat.lineTotal()).isEqualTo(Money.ofKurus(26000));
        assertThat(result.lines().stream().filter(l -> l != meat)).allMatch(l -> l.offer().chain().code().equals("carrefour"));
    }

    @Test
    void ramenSpringOnionIsBoughtFromHakmarAndOnlyTheUnpricedItemsAreMissing() {
        // Konsey 10.11, madde 2: Taze soğan CarrefourSA'da yok; yalnız Hakmar satıyor (V7: ürün 051R, 29,95 TL;
        // 19.11.2026 yenilemesinde de Hakmar 29,95 TL). Eski test "hiçbir zincirde yok" diyordu; V7 sonradan Hakmar
        // fiyatını ekledi, yani eski varsayım bayattı.
        // 19.11.2026 yenilemesi (V20): Soya filizi ve Susam yağı artık hiçbir markette fiyatlı değil; yalnız onlar eksik.
        var result = (PricingResult.Priced) strategy.price(CartLines.merge(List.of(recipe("ramen"))));
        assertThat(result.missingNames()).containsExactlyInAnyOrder("Soya filizi", "Susam yağı");
        assertThat(result.total().kurus()).isPositive();
        var onion = result.lines().stream().filter(l -> l.line().ingredient().name().equals("Taze soğan")).findFirst()
                .orElseThrow();
        assertThat(onion.offer().chain().code()).isEqualTo("hakmar");
    }

    @Test
    void onionPriceFallsWithServingsBecauseItIsWeighed() {
 // kişi azalınca soğanın fiyatı düşmeli; mercimek gibi paketli ürün tam paket kalır.
        var six = (PricingResult.Priced) strategy.price(CartLines.merge(List.of(recipe("etli-kuru-fasulye"))));
        var one = (PricingResult.Priced) strategy.price(CartLines.merge(List.of(recipe("etli-kuru-fasulye").scaledTo(1))));
        var onionSix = six.lines().stream().filter(l -> l.line().ingredient().name().equals("Soğan")).findFirst().orElseThrow();
        var onionOne = one.lines().stream().filter(l -> l.line().ingredient().name().equals("Soğan")).findFirst().orElseThrow();
        assertThat(onionSix.weighed()).isTrue();
        assertThat(onionOne.lineTotal().compareTo(onionSix.lineTotal())).isNegative();
        assertThat(one.total().compareTo(six.total())).isNegative();
    }
}
