package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import com.sofra.cart.CartLines;
import com.sofra.domain.Money;
import com.sofra.pricing.CartPricingStrategy;
import com.sofra.pricing.PricedLine;
import com.sofra.pricing.PricingResult;
import com.sofra.pricing.StoreShare;
import com.sofra.recipe.RecipeRepository;
import jakarta.servlet.http.Cookie;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

/**
 * Konsey 10.11 kuralı: (1) seçili mağazada satılan malzeme orada fiyatlanır; (2) satılmıyorsa başka mağazadan
 * fiyatlanır ve satırda o mağazanın adı yazar; (3) hiçbir mağazada yoksa "yok" listesine girer.
 * Veri: Dana kuşbaşı yalnız Tarım Kredi'de (V2, ürün 0I1A, 260,00 TL); CarrefourSA seçili mağaza.
 */
@Transactional
class FallbackPricingTest extends IntegrationTest {

    private static final Cookie EN = new Cookie(SettingsController.LANG, "en");

    @Autowired
    MockMvc mvc;
    @Autowired
    JdbcTemplate jdbc;
    @Autowired
    RecipeRepository recipes;
    @Autowired
    CartPricingStrategy strategy;

    /** Çerez verilmezse Türkçe varsayılan: boş çerez listesi MockMvc'de hata verir, bu yüzden Türkçe çerezi gönderilir. */
    private static Cookie[] withLang(Cookie[] cookies) {
        return cookies.length > 0 ? cookies : new Cookie[] {new Cookie(SettingsController.LANG, "tr")};
    }

    private String cartPage(MockHttpSession session, Cookie... cookies) throws Exception {
        return mvc.perform(get("/sepet").session(session).cookie(withLang(cookies))).andExpect(status().isOk()).andReturn()
                .getResponse().getContentAsString();
    }

    private String recipePage(Cookie... cookies) throws Exception {
        return mvc.perform(get("/tarif/etli-kuru-fasulye").cookie(withLang(cookies))).andExpect(status().isOk()).andReturn()
                .getResponse().getContentAsString();
    }

    private MockHttpSession cartWith(String slug) throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/" + slug).session(session));
        return session;
    }

    /** Hiçbir mağazanın satmadığı bir malzemeyi etli kuru fasulyeye ekler. */
    private void addSaffronToTheRecipe() {
        jdbc.update("INSERT INTO ingredient (name, name_en, is_staple) VALUES ('Safran', 'Saffron', FALSE)");
        jdbc.update("INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) "
                + "SELECT r.id, i.id, 20, 100, 'g', 100 FROM recipe r, ingredient i "
                + "WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Safran'");
    }

    private static int count(String html, String part) {
        return html.split(java.util.regex.Pattern.quote(part), -1).length - 1;
    }

    // (a) madde 1 ve 2

    @Test
    void itemTheSelectedStoreDoesNotSellIsPricedFromAnotherStoreAndShowsItsName() throws Exception {
        for (String html : List.of(recipePage(), cartPage(cartWith("etli-kuru-fasulye")))) {
            // yalnız Dana kuşbaşı başka mağazadan: tek etiket. Fasulye, soğan, tereyağı, salça CarrefourSA'da kalır.
            assertThat(count(html, "class=\"item__store\"")).isEqualTo(1);
            assertThat(html).contains(">(Tarım Kredi)</span>", "Seçili mağazada yok; Tarım Kredi mağazasından alınır.",
                    "Donuk Dana Kuşbaşı 400 Gr", "260,00 ₺");
        }
    }

    @Test
    void itemTheSelectedStoreSellsStaysThereWithNoStoreLabel() throws Exception {
        // etsiz kuru fasulyenin her malzemesi CarrefourSA'da var: hiçbir satırda mağaza etiketi yok
        String html = cartPage(cartWith("etsiz-kuru-fasulye"));
        assertThat(html).doesNotContain("item__store", "Mağazalar:");
    }

    // (b) madde 3

    @Test
    void itemNoStoreSellsIsMissingWithTheDecidedWordingAndStaysOutOfTheTotal() throws Exception {
        addSaffronToTheRecipe();
        MockHttpSession session = cartWith("etli-kuru-fasulye");

        String cart = cartPage(session);
        assertThat(cart).contains("Hiçbir markette fiyatı yok: Safran. Pazardan ya da manavdan al; toplama girmedi.",
                "Hiçbir markette fiyatı yok (pazar, manav).", "Fiyatı yok", "575,39 ₺");
        assertThat(cart).doesNotContain("Mağazada yok", "Dana kuşbaşı, Safran");

        assertThat(recipePage()).contains(
                "Hiçbir markette fiyatı yok: Safran. Pazardan ya da manavdan al; fiyata girmedi.", "575,39 ₺");
    }

    // (c) toplam

    @Test
    void totalEqualsTheSumOfAllPricedLinesAcrossStores() {
        var both = CartLines.merge(List.of(recipes.findBySlug("etli-kuru-fasulye").orElseThrow(),
                recipes.findBySlug("etsiz-kuru-fasulye").orElseThrow()));
        var priced = (PricingResult.Priced) strategy.price(both);

        Money linesSum = priced.lines().stream().map(PricedLine::lineTotal).reduce(Money.ZERO, Money::plus);
        Money sharesSum = StoreShare.of(priced).stream().map(StoreShare::subtotal).reduce(Money.ZERO, Money::plus);
        assertThat(priced.total()).isEqualTo(linesSum).isEqualTo(sharesSum);
        assertThat(priced.lines()).extracting(l -> l.offer().chain().code()).contains("carrefour", "tarim_kredi");
        assertThat(StoreShare.of(priced)).hasSize(2);
        // 575,39 TL (etli, bkz. yukarı) + 298,09 TL (etsiz) - ortak malzemelerin tek kez alınmasıyla düşen 194,86 TL
        // = 678,62 TL (CarrefourSA 418,62 + Tarım Kredi 260,00)
        assertThat(priced.total()).isEqualTo(Money.ofKurus(67862));
    }

    @Test
    void cartPageShowsTheStoreSharesThatAddUpToTheTotal() throws Exception {
        String html = cartPage(cartWith("etli-kuru-fasulye"));
        // 315,39 TL CarrefourSA + 260,00 TL Tarım Kredi = 575,39 TL
        assertThat(html).contains("Mağazalar:", "CarrefourSA: 4 ürün", "Tarım Kredi: 1 ürün", "575,39 ₺");
        assertThat(31539L + 26000L).isEqualTo(57539L);
    }

    // (d) İngilizce

    @Test
    void englishPagesShowTheEnglishEquivalentsOfTheFallbackTexts() throws Exception {
        addSaffronToTheRecipe();
        MockHttpSession session = cartWith("etli-kuru-fasulye");

        String recipe = recipePage(EN);
        assertThat(recipe).contains("Stores:", "CarrefourSA: 4 items", "Tarım Kredi: 1 item", "(Tarım Kredi)",
                "Not in the chosen store; bought at Tarım Kredi.",
                "No store has a price for: Saffron. Buy it at a market stall; not included in the price.",
                "No store has a price for it (market stall).", "No price");
        assertThat(recipe).doesNotContain("Mağazalar:", "Seçili mağazada yok", "Hiçbir markette", "Fiyatı yok");

        String cart = cartPage(session, EN);
        assertThat(cart).contains("Stores:", "Tarım Kredi: 1 item", "Not in the chosen store; bought at Tarım Kredi.",
                "No store has a price for: Saffron. Buy it at a market stall; not included in the total.");
        assertThat(cart).doesNotContain("Mağazalar:", "Hiçbir markette", "Pazardan ya da manavdan");
    }
}
