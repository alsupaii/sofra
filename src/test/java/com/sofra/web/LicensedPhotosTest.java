package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;

import com.sofra.IntegrationTest;
import com.sofra.recipe.RecipeRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

/** Konsey kararı 09.11: canlıdaki varsayılan ayar (licensed-only=true). Lisansı kayıtlı olmayan fotoğraf görünmez. */
@Transactional
@TestPropertySource(properties = "sofra.photos.licensed-only=true")
class LicensedPhotosTest extends IntegrationTest {

    @Autowired
    RecipeRepository recipes;
    @Autowired
    JdbcTemplate jdbc;
    @Autowired
    MockMvc mvc;

    @Test
    void onlyARecipeWithARecordedLicenseShowsItsPhoto() throws Exception {
        jdbc.update("UPDATE recipe SET photo_license = 'CC0', photo_author = 'Test', photo_source_url = 'https://commons.wikimedia.org/' "
                + "WHERE slug = 'menemen'");
        jdbc.update("UPDATE recipe SET photo_license = '' WHERE slug = 'kisir'"); // sütun NOT NULL: boş = lisans yok

        assertThat(recipes.findBySlug("menemen").orElseThrow().photoPath()).isEqualTo("/img/recipes/menemen-cizim.jpg");
        var kisir = recipes.findBySlug("kisir").orElseThrow();
        assertThat(kisir.hasPhoto()).isFalse();
        assertThat(kisir.photoAuthor()).isNull();

        String credits = mvc.perform(get("/gorseller")).andReturn().getResponse().getContentAsString();
        assertThat(credits).contains("Fotoğraf bekleniyor.", "Çizim: Sofra")
                .doesNotContain("kisir.jpg", "Bu fotoğrafın lisansı doğrulanmadı.");
        assertThat(mvc.perform(get("/tarif/kisir")).andReturn().getResponse().getContentAsString())
                .contains("bekliyor.svg").doesNotContain("kisir.jpg");
    }
}
