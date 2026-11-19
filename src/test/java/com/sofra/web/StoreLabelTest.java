package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrlPattern;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import com.sofra.order.OrderForm;
import jakarta.servlet.http.Cookie;
import java.time.LocalDateTime;
import java.time.ZoneId;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

/**
 * Döngü 2: toplamın yanındaki mağaza etiketi doğru söylesin. Etli kuru fasulye iki mağazadan gelir (CarrefourSA 4 ürün,
 * Tarım Kredi 1 ürün: dana kuşbaşı); etsiz kuru fasulyenin her malzemesi CarrefourSA'da. Seçili mağaza CarrefourSA.
 */
@Transactional
class StoreLabelTest extends IntegrationTest {

    private static final Cookie TR = new Cookie(SettingsController.LANG, "tr");
    private static final Cookie EN = new Cookie(SettingsController.LANG, "en");
    private static final Cookie SEEN = new Cookie(IntroController.SEEN, "1");

    @Autowired
    MockMvc mvc;
    @Autowired
    JdbcTemplate jdbc;

    private String body(org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder request)
            throws Exception {
        return mvc.perform(request).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
    }

    private String recipe(String slug, Cookie lang) throws Exception {
        return body(get("/tarif/" + slug).cookie(lang));
    }

    private String cart(String slug, Cookie lang) throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/" + slug).session(session));
        return body(get("/sepet").session(session).cookie(lang));
    }

    private String explore(Cookie lang) throws Exception {
        return body(get("/").cookie(lang, SEEN));
    }

    /** Hiçbir mağazanın satmadığı tek malzemeli deneme tarifi (yalnız sofra_test, işlem sonunda geri alınır). */
    private void addRecipeNoStorePrices() {
        jdbc.update("INSERT INTO ingredient (name, name_en, is_staple) VALUES ('Safran', 'Saffron', FALSE)");
        jdbc.update("INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, "
                + "photo_file, photo_author, photo_license, photo_source_url) "
                + "VALUES ('safran-denemesi', 'Safran denemesi', 5, 2, 'Karıştır.', 's', 'https://ornek.test', "
                + "'etli-kuru-fasulye-cc.jpg', 'a', 'l', 'https://ornek.test')");
        jdbc.update("INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) "
                + "SELECT r.id, i.id, 1, 1, 'g', 1 FROM recipe r, ingredient i "
                + "WHERE r.slug = 'safran-denemesi' AND i.name = 'Safran'");
    }

    // Tarif sayfası: tabak etiketi ve alt çubuk

    @Test
    void multiStoreRecipeDoesNotAttributeTheTotalToCarrefourSaOnly() throws Exception {
        String html = recipe("etli-kuru-fasulye", TR);
        assertThat(html).contains("575,39 ₺", "2 market, 6 kişilik", "2 market, tahmini",
                "CarrefourSA: 4 ürün", "Tarım Kredi: 1 ürün");
        assertThat(html).doesNotContain("CarrefourSA, 6 kişilik", "CarrefourSA, tahmini");
    }

    @Test
    void singleStoreRecipeKeepsTheOldWording() throws Exception {
        String html = recipe("etsiz-kuru-fasulye", TR);
        assertThat(html).containsPattern("CarrefourSA, \\d+ kişilik").contains("CarrefourSA, tahmini");
        assertThat(html).doesNotContain("2 market", "Mağazalar:");
    }

    @Test
    void englishMultiStoreRecipe() throws Exception {
        String html = recipe("etli-kuru-fasulye", EN);
        assertThat(html).contains("2 stores, serves 6", "2 stores, estimate");
        assertThat(html).doesNotContain("CarrefourSA, serves", "CarrefourSA, estimate", "2 market", "kişilik", "tahmini");
    }

    @Test
    void englishSingleStoreRecipeKeepsTheOldWording() throws Exception {
        String html = recipe("etsiz-kuru-fasulye", EN);
        assertThat(html).containsPattern("CarrefourSA, serves \\d+").contains("CarrefourSA, estimate");
        assertThat(html).doesNotContain("2 stores");
    }

    // Keşfet kartları

    @Test
    void exploreCardsShowTheStoreCountOnlyWhenTheTotalSpansStores() throws Exception {
        String tr = explore(TR);
        assertThat(tr).contains("<span class=\"tag__s\">2 market</span>", "<span class=\"tag__s\">CarrefourSA</span>");
        String en = explore(EN);
        assertThat(en).contains("<span class=\"tag__s\">2 stores</span>", "<span class=\"tag__s\">CarrefourSA</span>");
        assertThat(en).doesNotContain("2 market");
    }

    // Sepet

    @Test
    void cartBarAndNoteForMultiStoreCartDoNotNameOnlyCarrefourSa() throws Exception {
        String html = cart("etli-kuru-fasulye", TR);
        assertThat(html).contains("575,39 ₺", "2 market, tahmini", "Fiyatlar marketfiyati.org.tr kaydından");
        assertThat(html).doesNotContain("CarrefourSA, tahmini", "Fiyatlar CarrefourSA için");
        String en = cart("etli-kuru-fasulye", EN);
        assertThat(en).contains("2 stores, estimate", "Prices come from marketfiyati.org.tr");
        assertThat(en).doesNotContain("CarrefourSA, estimate", "Prices for CarrefourSA");
    }

    @Test
    void cartBarAndNoteForSingleStoreCartKeepTheOldWording() throws Exception {
        String html = cart("etsiz-kuru-fasulye", TR);
        assertThat(html).contains("CarrefourSA, tahmini", "Fiyatlar CarrefourSA için").doesNotContain("2 market");
        String en = cart("etsiz-kuru-fasulye", EN);
        assertThat(en).contains("CarrefourSA, estimate", "Prices for CarrefourSA").doesNotContain("2 stores");
    }

    // Ödeme ve sipariş

    private MockHttpSession loggedInWith(String slug) throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/kayit").session(session).param("ad", "Ayşe").param("eposta", "ayse@ornek.com")
                .param("sifre", "domates123").param("kisi", "2")).andExpect(redirectedUrl("/hesap"));
        mvc.perform(post("/sepet/ekle/" + slug).param("kisi", "6").session(session));
        return session;
    }

    private String placeOrder(MockHttpSession session, Cookie lang) throws Exception {
        String location = mvc.perform(post("/odeme").session(session).cookie(lang).param("teslimat",
                        OrderForm.slots(LocalDateTime.now(ZoneId.of("Europe/Istanbul"))).get(0)))
                .andExpect(redirectedUrlPattern("/siparis/*?yeni=1")).andReturn().getResponse().getRedirectedUrl();
        return body(get(location).session(session).cookie(lang));
    }

    @Test
    void checkoutAndOrderNameBothStoresWhenTheOrderSpansStores() throws Exception {
        MockHttpSession session = loggedInWith("etli-kuru-fasulye");
        String pay = body(get("/odeme").session(session).cookie(TR));
        assertThat(pay).contains("CarrefourSA + Tarım Kredi", "2 market, demo sipariş");
        assertThat(pay).doesNotContain("CarrefourSA, demo sipariş");

        String order = placeOrder(session, TR);
        assertThat(order).contains("575,39 ₺", "CarrefourSA + Tarım Kredi");
        assertThat(body(get("/hesap").session(session).cookie(TR))).contains("CarrefourSA + Tarım Kredi, ");
    }

    @Test
    void englishCheckoutForMultiStoreOrder() throws Exception {
        MockHttpSession session = loggedInWith("etli-kuru-fasulye");
        String pay = body(get("/odeme").session(session).cookie(EN));
        assertThat(pay).contains("CarrefourSA + Tarım Kredi", "2 stores, demo order");
        assertThat(pay).doesNotContain("2 market", "CarrefourSA, demo order");
    }

    @Test
    void singleStoreOrderKeepsTheOldWording() throws Exception {
        MockHttpSession session = loggedInWith("etsiz-kuru-fasulye");
        String pay = body(get("/odeme").session(session).cookie(TR));
        assertThat(pay).contains("CarrefourSA, demo sipariş").doesNotContain(" + ", "2 market");
        String order = placeOrder(session, TR);
        assertThat(order).contains("CarrefourSA").doesNotContain("CarrefourSA +");
    }

    // Madde 2: "mağazada yok" başlıkları

    @Test
    void noStorePriceHeadingsUseTheDecidedWordingInTurkish() throws Exception {
        addRecipeNoStorePrices();
        String recipe = recipe("safran-denemesi", TR);
        assertThat(recipe).contains("Hiçbir markette fiyatı yok: bu tarifin malzemeleri.");
        assertThat(recipe).doesNotContain("mağazada yok");
        String cart = cart("safran-denemesi", TR);
        assertThat(cart).contains("<h1>Hiçbir markette fiyatı yok</h1>", "Hiçbir markette fiyatı yok: Safran.");
        assertThat(cart).doesNotContain("mağazada yok", "Bu ürünler");
    }

    @Test
    void noStorePriceHeadingsUseTheDecidedWordingInEnglish() throws Exception {
        addRecipeNoStorePrices();
        String recipe = recipe("safran-denemesi", EN);
        assertThat(recipe).contains("No store has a price for the ingredients of this recipe.");
        assertThat(recipe).doesNotContain("does not sell", "Hiçbir markette");
        String cart = cart("safran-denemesi", EN);
        assertThat(cart).contains("<h1>No store has a price</h1>", "No store has a price for: Saffron.");
        assertThat(cart).doesNotContain("does not sell", "Hiçbir markette");
    }

    // Madde 3: hiçbir malzemenin hiçbir mağazada fiyatı yok

    @Test
    void recipeWithNoPriceAnywhereShowsNoTotalAndNoStoreName() throws Exception {
        addRecipeNoStorePrices();
        String html = recipe("safran-denemesi", TR);
        assertThat(html).doesNotContain("tag--hero", "market, ", "CarrefourSA, tahmini", "Mağazalar:");
        assertThat(html).contains("Fiyat yok", "Fiyatı yok");
        assertThat(body(get("/tarifler").cookie(TR, SEEN))).contains("Safran denemesi", "Fiyatı yok");
        String en = recipe("safran-denemesi", EN);
        assertThat(en).contains("No price").doesNotContain("tag--hero", "stores, estimate");
    }

    @Test
    void cartWithNoPriceAnywhereHasNoTotalBarAndListsTheMissingItem() throws Exception {
        addRecipeNoStorePrices();
        String html = cart("safran-denemesi", TR);
        assertThat(html).contains("Hiçbir markette fiyatı yok: Safran.", "Hiçbir markette fiyatı yok (pazar, manav).");
        assertThat(html).doesNotContain("tahmini", "Mağazalar:", "Fiyatlar CarrefourSA için", "0,00 ₺");
    }
}
