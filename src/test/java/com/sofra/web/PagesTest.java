package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

@Transactional
class PagesTest extends IntegrationTest {

    @Autowired
    MockMvc mvc;
    @Autowired
    JdbcTemplate jdbc;

    @Test
    void exploreListsAllFiveRecipesWithPlateAndMeta() throws Exception {
        mvc.perform(get("/").cookie(new jakarta.servlet.http.Cookie("sofra_tanitim", "1"))).andExpect(status().isOk())
                .andExpect(content().string(containsString("Etli kuru fasulye")))
                .andExpect(content().string(containsString("Etsiz kuru fasulye")))
                .andExpect(content().string(containsString("Mercimek çorbası")))
                .andExpect(content().string(containsString("Menemen")))
                .andExpect(content().string(containsString("Şehriyeli pirinç pilavı")))
                .andExpect(content().string(containsString("575,39 ₺")))
                .andExpect(content().string(containsString("80 dk")))
                .andExpect(content().string(containsString("6 kişilik")))
                .andExpect(content().string(containsString("/img/recipes/etli-kuru-fasulye-cizim.jpg")));
    }

    @Test
    void recipePageShowsPricesSourceAndTwoIngredientGroupsWithoutPhotoCredit() throws Exception {
        String html = mvc.perform(get("/tarif/etli-kuru-fasulye")).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        assertThat(html).contains("Alışveriş listesi", "Evde olması beklenenler", "Biber salçası", "Tarifin aslı: yemek.com",
                "https://www.yemek.com/tarif/etli-kuru-fasulye/", "575,39 ₺", "6</b> kişi",
                "Kuru Fasulye 1 Kg, 2 su bardağı kullanılır", "(Tarım Kredi)");
        // Konsey 10.11: Dana kuşbaşı CarrefourSA'da yok, Tarım Kredi'den alınır; artık "yok" listesinde değil.
        assertThat(html).doesNotContain("Hiçbir markette fiyatı yok");
        assertThat(html).doesNotContain("E4024"); // atıf Görseller sayfasında (Samet: fotoğraf altında kaynak yazmasın)
    }

    @Test
    void creditsPageNamesEveryPhotoAuthorAndLicense() throws Exception {
        mvc.perform(get("/gorseller")).andExpect(status().isOk())
                .andExpect(content().string(containsString("Fotoğraf değildir")))
                // 10.11 (V18): bütün görseller Sofra'nın kendi çizimi; lisans sorunu kalmadı
                .andExpect(content().string(containsString("Çizim: Sofra, koddan çizildi.")))
                .andExpect(content().string(not(containsString("Bu fotoğrafın lisansı doğrulanmadı."))))
                .andExpect(content().string(not(containsString("Samet seçti"))))
                .andExpect(content().string(containsString("https://www.budgetbytes.com/sticky-ginger-soy-glazed-chicken/")))
                .andExpect(content().string(containsString(">budgetbytes.com<")));
    }

    @Test
    void servingsScaleQuantitiesAndPackagesOnTheRecipePage() throws Exception {
        String html = mvc.perform(get("/tarif/etli-kuru-fasulye").param("kisi", "12"))
                .andReturn().getResponse().getContentAsString();
        // 12 kişi: 4 su bardağı fasulye = 760 g, 1 kg paket yeter
        assertThat(html).contains("12</b> kişi", "Kuru Fasulye 1 Kg, 4 su bardağı kullanılır");

        html = mvc.perform(get("/tarif/etli-kuru-fasulye").param("kisi", "8"))
                .andReturn().getResponse().getContentAsString();
        assertThat(html).contains("2⅔ su bardağı");
    }

    @Test
    void servingsOutsideOneToTwelveAreClamped() throws Exception {
        mvc.perform(get("/tarif/menemen").param("kisi", "99"))
                .andExpect(content().string(containsString("12</b> kişi")));
        mvc.perform(get("/tarif/menemen").param("kisi", "0"))
                .andExpect(content().string(containsString("1</b> kişi")));
    }

    @Test
    void unknownRecipeIs404() throws Exception {
        mvc.perform(get("/tarif/yok-boyle-bir-tarif")).andExpect(status().isNotFound());
    }

    @Test
    void emptyCartShowsEmptyStateWithLinkToExplore() throws Exception {
        mvc.perform(get("/sepet")).andExpect(status().isOk())
                .andExpect(content().string(containsString("Sepetin boş")))
                .andExpect(content().string(containsString("Tariflere bak")));
    }

    @Test
    void twoRecipesShareOneBeanLineAndBuyPackagesForTheSum() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session));
        mvc.perform(post("/sepet/ekle/etsiz-kuru-fasulye").session(session));

        String html = mvc.perform(get("/sepet").session(session)).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        // 2 + 2 su bardağı = 760 g: 1 kg paket yeter. Tereyağı 1 + 5 kaşık = 90 g: 100 g paket 1 tane yeter.
 // aynı malzeme iki tarifte geçerse miktarlar toplanır ve iki tarifte de toplam yazar.
        assertThat(html).contains("CarrefourSA", "Kuru Fasulye 1 Kg, 4 su bardağı kullanılır",
                "6 yemek kaşığı kullanılır", "678,62 ₺", "Etsiz kuru fasulye ile ortak. Miktarlar toplandı, bir kez alınır.");
        assertThat(html).doesNotContain("Kuru Fasulye 1 Kg x2");
    }

    @Test
    void cartShowsRealStoreTotalWithDateAndEstimateBadge() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session)).andExpect(redirectedUrl("/sepet"));
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session)); // ikinci ekleme aynı sonucu verir

        mvc.perform(get("/sepet").session(session)).andExpect(status().isOk())
                .andExpect(content().string(containsString("CarrefourSA")))
                .andExpect(content().string(containsString("575,39 ₺")))
                .andExpect(content().string(containsString("tahmini")))
                .andExpect(content().string(containsString("19.11.2026")))
                .andExpect(content().string(containsString("Kuru Fasulye 1 Kg, 2 su bardağı kullanılır")))
                .andExpect(content().string(containsString("marketfiyati.org.tr")));
    }

    @Test
    void cartBuysWhatTheStoreDoesNotSellFromAnotherStoreAndNamesIt() throws Exception {
        // Konsey 10.11, madde 2: Dana kuşbaşı Tarım Kredi'den alınır, satırda mağazanın adı yazar.
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session));

        String html = mvc.perform(get("/sepet").session(session)).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        assertThat(html).contains("(Tarım Kredi)", "Tarım Kredi: 1 ürün", "CarrefourSA: 4 ürün", "Siparişe geç")
                .doesNotContain("Hiçbir markette fiyatı yok", "Marketlere göre");
    }

    @Test
    void cartRecipeOpensWithTheArrowNextToIt() throws Exception {
 // ok tarifin yanında; basınca malzemeler aşağı açılır.
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etsiz-kuru-fasulye").session(session));

        String html = mvc.perform(get("/sepet").session(session)).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        assertThat(html).contains("<details class=\"group\"", "data-key=\"r-etsiz-kuru-fasulye\"", "298,09 ₺",
                "Evde var, çıkar");
    }

    @Test
    void cartListsAnIngredientNoStoreSellsAsMissing() throws Exception {
        jdbc.update("INSERT INTO ingredient (name, is_staple) VALUES ('Safran', FALSE)");
        jdbc.update("INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) "
                + "SELECT r.id, i.id, 20, 100, 'g', 100 FROM recipe r, ingredient i "
                + "WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Safran'");
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session));

        mvc.perform(get("/sepet").session(session)).andExpect(status().isOk())
                .andExpect(content().string(containsString("Safran")))
                // Konsey 10.11, madde 3: hiçbir mağazada olmayan malzeme "yok" listesine girer; Dana kuşbaşı girmez.
                .andExpect(content().string(containsString(
                        "Hiçbir markette fiyatı yok: Safran. Pazardan ya da manavdan al; toplama girmedi.")))
                .andExpect(content().string(not(containsString("Dana kuşbaşı, Safran"))));
    }

    @Test
    void removingARecipeTakesItsItemsOutAndLastRemovalEmptiesTheCart() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session));
        mvc.perform(post("/sepet/ekle/etsiz-kuru-fasulye").session(session));

        mvc.perform(post("/sepet/cikar/etli-kuru-fasulye").session(session)).andExpect(redirectedUrl("/sepet"));
        String html = mvc.perform(get("/sepet").session(session)).andReturn().getResponse().getContentAsString();
        assertThat(html).doesNotContain("Dana kuşbaşı").contains("Etsiz kuru fasulye", "298,09 ₺");

        mvc.perform(post("/sepet/cikar/etsiz-kuru-fasulye").session(session));
        mvc.perform(get("/sepet").session(session)).andExpect(content().string(containsString("Sepetin boş")));
    }

    @Test
    void markingAnIngredientAsAtHomeDropsItAndUndoBringsItBack() throws Exception {
        long paste = jdbc.queryForObject("SELECT id FROM ingredient WHERE name = 'Biber salçası'", Long.class);
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session));

        mvc.perform(post("/sepet/evde-var/" + paste).session(session)).andExpect(redirectedUrl("/sepet"));
        String html = mvc.perform(get("/sepet").session(session)).andReturn().getResponse().getContentAsString();
        assertThat(html).doesNotContain("Tat Tatlı Biber Salçası Cam 550 Gr").contains("465,39 ₺", "Evde var", "Listeye geri al");

        mvc.perform(post("/sepet/geri-al/" + paste).session(session)).andExpect(redirectedUrl("/sepet"));
        mvc.perform(get("/sepet").session(session))
                .andExpect(content().string(containsString("Tat Tatlı Biber Salçası Cam 550 Gr")))
                .andExpect(content().string(containsString("575,39 ₺")));
    }

    @Test
    void changingServingsInTheCartRepricesIt() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").param("kisi", "12").session(session));
        String html = mvc.perform(get("/sepet").session(session)).andReturn().getResponse().getContentAsString();
        assertThat(html).contains("12</b> kişi", "Kuru Fasulye 1 Kg, 4 su bardağı kullanılır");

        mvc.perform(post("/sepet/kisi/etli-kuru-fasulye").param("kisi", "3").session(session))
                .andExpect(redirectedUrl("/sepet"));
        html = mvc.perform(get("/sepet").session(session)).andReturn().getResponse().getContentAsString();
        assertThat(html).contains("3</b> kişi", "Kuru Fasulye 1 Kg, 1 su bardağı kullanılır");
    }

    @Test
    void addingTheSameRecipeAgainUpdatesServingsInsteadOfDuplicating() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/menemen").session(session));
        mvc.perform(post("/sepet/ekle/menemen").param("kisi", "2").session(session));
        String html = mvc.perform(get("/sepet").session(session)).andReturn().getResponse().getContentAsString();
        assertThat(html).contains("2</b> kişi");
        assertThat(html.split("class=\"group\"", -1)).hasSize(2);
    }

    @Test
    void removingARecipeNotInTheCartIsHarmless() throws Exception {
        mvc.perform(post("/sepet/cikar/etli-kuru-fasulye")).andExpect(redirectedUrl("/sepet"));
    }

    @Test
    void addingUnknownRecipeIs404() throws Exception {
        mvc.perform(post("/sepet/ekle/yok")).andExpect(status().isNotFound());
    }

    @Test
    void footerShowsVersionAndPriceDate() throws Exception {
        mvc.perform(get("/").cookie(new jakarta.servlet.http.Cookie("sofra_tanitim", "1"))).andExpect(status().isOk())
                .andExpect(content().string(containsString("Sürüm")))
                .andExpect(content().string(containsString("Fiyat tarihi: 19.11.2026")));
    }

    @Test
    void healthReportsDatabaseCounts() throws Exception {
        mvc.perform(get("/health")).andExpect(status().isOk())
                .andExpect(jsonPath("$.status", is("UP")))
                .andExpect(jsonPath("$.recipes", is(58)))
                .andExpect(jsonPath("$.prices", is(291)))
                .andExpect(jsonPath("$.priceDate", is("19.11.2026")));
    }

    @Test
    void strictSecurityHeadersAreSent() throws Exception {
        mvc.perform(get("/").cookie(new jakarta.servlet.http.Cookie("sofra_tanitim", "1"))).andExpect(header().string("Content-Security-Policy", containsString("default-src 'self'")))
                .andExpect(header().string("X-Content-Type-Options", "nosniff"));
    }

    @Test
    void pagesContainNoInlineStyleOrScript() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etsiz-kuru-fasulye").session(session));
        for (String url : new String[] {"/", "/tanitim", "/tarifler?hedef=sporcu", "/tarif/etli-kuru-fasulye", "/sepet", "/gorseller"}) {
            String html = mvc.perform(get(url).session(session).cookie(new jakarta.servlet.http.Cookie("sofra_tanitim", "1"))).andReturn().getResponse().getContentAsString();
            // Betik yalnız dosyadan gelir (src=); satır içi betik ve stil yok.
            assertThat(html).doesNotContain(" style=").doesNotContain("—").doesNotContainPattern("<script(?![^>]*\\bsrc=)");
        }
    }
}
