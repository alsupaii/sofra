package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import com.sofra.domain.Recipe;
import com.sofra.pricing.CartPricingStrategy;
import com.sofra.pricing.PricingResult;
import com.sofra.recipe.Goal;
import com.sofra.recipe.RecipeRepository;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

/** etli, tavuklu, balık, sporcu, tatlı, sağlıklı, vegan; her birinde en az 10 tarif. Fotoğrafı Ürün sahibi verir. */
@Transactional
class CategoryTest extends IntegrationTest {

    @Autowired
    MockMvc mvc;

    @Autowired
    RecipeRepository recipes;

    @Autowired
    CartPricingStrategy strategy;

    private String page(String url) throws Exception {
        return mvc.perform(get(url).cookie(new Cookie(IntroController.SEEN, "1"))).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
    }

    @Test
    void everyCategoryHasAtLeastTenRecipes() throws Exception {
        assertThat(Goal.values()).extracting(Goal::label)
                .containsExactly("Etli", "Tavuklu", "Balık", "Sporcu", "Tatlı", "Sağlıklı", "Vegan");
        for (Goal g : Goal.values()) {
            String html = page("/tarifler?hedef=" + g.code());
            assertThat(html.split("class=\"tile\"", -1).length - 1).as(g.code()).isGreaterThanOrEqualTo(10);
            assertThat(html).contains(g.label() + " tarifler");
        }
    }

    @Test
    void oldDoyurucuFilterIsGoneAndShowsAllRecipes() throws Exception {
        String html = page("/tarifler?hedef=doyurucu");
        assertThat(html).contains("Tüm tarifler").doesNotContain(">Doyurucu<");
        assertThat(html.split("class=\"tile\"", -1)).hasSize(recipes.findAll().size() + 1);
    }

    @Test
    void veganRecipesHaveNoAnimalProducts() {
        var tags = recipes.tagsBySlug();
        var animal = java.util.List.of("Süt", "Tereyağı", "Yumurta", "Yoğurt", "Bal", "Kaşar peyniri", "Beyaz peynir",
                "Krema", "Sucuk", "Tavuk göğsü", "Et suyu tableti");
        for (Recipe r : recipes.findAll()) {
            if (tags.getOrDefault(r.slug(), java.util.Set.of()).contains(Goal.VEGAN)) {
                assertThat(r.lines()).as(r.slug()).extracting(l -> l.ingredient().name()).doesNotContainAnyElementsOf(animal);
            }
        }
    }

    @Test
    void everyRecipeHasSametsPhotoAndLiverIsTheOvenRecipe() throws Exception {
        // 17.10: son fotoğraf geldi (V15). Fotoğraf fırında ciğer; tarif de fırına döndü.
        assertThat(recipes.findAll()).hasSize(58).allMatch(Recipe::hasPhoto);
        Recipe ciger = recipes.findBySlug("ciger-sote").orElseThrow();
        assertThat(ciger.photoPath()).isEqualTo("/img/recipes/ciger-sote-cizim.jpg");
        assertThat(ciger.title()).isEqualTo("Fırında ciğer sote");
        assertThat(ciger.lines()).extracting(l -> l.ingredient().name())
                .containsExactly("Karaciğer", "Zeytinyağı", "Pul biber", "Kekik", "Tuz");
        assertThat(page("/tarif/ciger-sote")).contains("Önceden ısıtılmış fırında", "yemek.com/tarif/firinda-ciger-sote")
                .doesNotContain("bekliyor.svg");
        assertThat(page("/tarifler?hedef=etli")).doesNotContain("bekliyor.svg");
        assertThat(page("/gorseller")).contains("Çizim: Sofra").doesNotContain("Fotoğraf bekleniyor.", "Bu fotoğrafın lisansı doğrulanmadı.");
    }

    @Test
    void everyRecipeShowsItsOwnDrawingAndTheFileExists() {
        // 10.11 (V18): 58 yemeğin hepsi Sofra'nın çizimi (<slug>-cizim.jpg), lisans CC0, kaynak bağlantısı yok.
        for (Recipe r : recipes.findAll()) {
            assertThat(r.isDrawing()).as(r.slug()).isTrue();
            assertThat(r.photoPath()).isEqualTo("/img/recipes/" + r.slug() + "-cizim.jpg");
            assertThat(r.photoLicense()).isEqualTo("CC0");
            assertThat(new java.io.File("src/main/resources/static" + r.photoPath())).as(r.slug()).exists();
        }
    }

    @Test
    void everyNewRecipeIsWrittenCompletelyAndPricedFromTheStore() {
        // ingredient adı yanlış yazılırsa satır sessizce düşer: satır sayısı tarifle aynı olmalı
        assertThat(recipes.findBySlug("arnavut-cigeri").orElseThrow().lines()).hasSize(11);
        assertThat(recipes.findBySlug("imam-bayildi").orElseThrow().lines()).hasSize(11);
        assertThat(recipes.findBySlug("kisir").orElseThrow().lines()).hasSize(11);
        // Bu malzemelerin hiçbir markette fiyatı yok: bilinen eksik küme. V21 (20.11.2026) somon, çipura, mezgit ve
        // közlenmiş biberi bugün satılan ürüne bağladı; onlar artık kümede değil.
        // Fiyatlanan her tarifte eksik malzeme bu kümenin dışına çıkamaz. Fiyatı olmayan bir malzeme tarif fiyatını
        // bozmaz; yalnız bütün alışveriş malzemeleri bu kümedeyse tarif hiç fiyatlanamaz (ciger-sote: yalnız Karaciğer).
        var noPriceAnywhere = java.util.Set.of("Susam yağı", "Soya filizi", "Karaciğer", "Maydanoz", "Dereotu",
                "Taze nane");
        for (Recipe r : recipes.findAll()) {
            assertThat(r.lines()).as(r.slug()).isNotEmpty();
            var result = strategy.price(r.lines());
            if (r.slug().equals("ciger-sote")) {
                assertThat(result).as(r.slug()).isInstanceOf(PricingResult.NotInStore.class);
                assertThat(((PricingResult.NotInStore) result).missingNames()).as(r.slug()).containsExactly("Karaciğer");
            } else {
                assertThat(result).as(r.slug()).isInstanceOf(PricingResult.Priced.class);
                assertThat(((PricingResult.Priced) result).missingNames()).as(r.slug()).isSubsetOf(noPriceAnywhere);
            }
        }
    }

    @Test
    void herbsNoStoreSellsShowNoPrice() throws Exception {
        assertThat(page("/tarif/kisir")).contains("Fiyatı yok", "Maydanoz", "Taze nane", "Carrefour Köftelik Bulgur 1 Kg");
        assertThat(page("/tarif/hamsi-tava")).contains("Balık Dünyası Dondurulmuş Hamsi 500 Gr").doesNotContain("Fiyatı yok");
        // V21 (20.11.2026): somon bugün satılan CarrefourSA ürününe bağlandı; tarif yeniden tam fiyatlı.
        assertThat(page("/tarif/firinda-somon")).contains("Somon Dilim Hazır, tartıyla 400 g").doesNotContain("Fiyatı yok");
    }
}
