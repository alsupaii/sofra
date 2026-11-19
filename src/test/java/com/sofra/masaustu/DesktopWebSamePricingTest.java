package com.sofra.masaustu;

import static org.assertj.core.api.Assertions.assertThat;

import com.sofra.IntegrationTest;
import com.sofra.domain.Recipe;
import com.sofra.domain.StoreChain;
import com.sofra.pricing.AbstractPricingStrategy;
import com.sofra.pricing.CartPricingStrategy;
import com.sofra.pricing.CheapestPerItemStrategy;
import com.sofra.pricing.PricingConfig;
import com.sofra.pricing.PricingResult;
import com.sofra.pricing.SingleStoreStrategy;
import com.sofra.pricing.SnapshotPriceSource;
import com.sofra.pricing.StoreWithFallbackStrategy;
import com.sofra.recipe.RecipeRepository;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;

/**
 * Döngü 3: masaüstü ve web aynı fiyat kuralını kullanır (StoreWithFallbackStrategy). Aynı sepet aynı toplamı verir.
 * Etli kuru fasulye (6 kişi): fasulye, soğan, tereyağı, salça CarrefourSA'da; dana kuşbaşı yalnız Tarım Kredi'de.
 */
class DesktopWebSamePricingTest extends IntegrationTest {

    @Autowired
    JdbcTemplate jdbc;
    @Autowired
    SnapshotPriceSource prices;
    @Autowired
    RecipeRepository recipes;
    @Autowired
    CartPricingStrategy web;

    private List<AbstractPricingStrategy> desktop() {
        List<StoreChain> stores = jdbc.query("SELECT id, code, name FROM store_chain ORDER BY id",
                (rs, i) -> new StoreChain(rs.getLong("id"), rs.getString("code"), rs.getString("name")));
        return SofraMasaustu.strategies(prices, stores);
    }

    private AbstractPricingStrategy desktopDefault() {
        return desktop().stream().filter(s -> s.store().code().equals(PricingConfig.DEFAULT_STORE_CODE)).findFirst()
                .orElseThrow();
    }

    @Test
    void desktopStoreStrategiesAreTheSameClassAsTheWeb() {
        assertThat(web).isInstanceOf(StoreWithFallbackStrategy.class);
        List<AbstractPricingStrategy> storeOnes = desktop().stream()
                .filter(s -> !(s instanceof CheapestPerItemStrategy)).toList();
        assertThat(storeOnes).isNotEmpty().allSatisfy(s -> assertThat(s)
                .isInstanceOf(StoreWithFallbackStrategy.class).isNotInstanceOf(SingleStoreStrategy.class));
    }

    @Test
    void desktopAndWebComputeTheSameTotalForEtliKuruFasulye() {
        Recipe recipe = recipes.getBySlug("etli-kuru-fasulye");
        PricingResult.Priced webResult = (PricingResult.Priced) web.price(recipe.lines());
        PricingResult.Priced desktopResult = (PricingResult.Priced) desktopDefault().price(new CartItem(recipe).lines());

        assertThat(desktopResult.total()).isEqualTo(webResult.total());
        assertThat(desktopResult.total().format()).isEqualTo("556,98 ₺");
        assertThat(desktopResult.storeCount()).isEqualTo(2).isEqualTo(webResult.storeCount());
        assertThat(desktopResult.missingNames()).isEqualTo(webResult.missingNames());
    }

    @Test
    void desktopCartWithTheSameRecipeGivesTheWebTotal() {
        Recipe recipe = recipes.getBySlug("etli-kuru-fasulye");
        ShoppingCart cart = new ShoppingCart();
        cart.add(new CartItem(recipe));
        PricingResult.Priced desktopResult = (PricingResult.Priced) desktopDefault().price(cart.lines());
        assertThat(desktopResult.total()).isEqualTo(((PricingResult.Priced) web.price(recipe.lines())).total());
    }
}
