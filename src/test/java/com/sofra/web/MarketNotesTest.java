package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import jakarta.servlet.http.Cookie;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

/** Keşfet'teki "Bugün ucuzlayanlar" ve "Bütçene göre"; tarifler sayfasındaki bütçe süzgeci. */
@Transactional
class MarketNotesTest extends IntegrationTest {

    private static final Pattern PRICE_BOX = Pattern.compile("class=\"price-box\">([0-9.]+),([0-9]{2}) ₺<");

    @Autowired
    MockMvc mvc;

    @Autowired
    JdbcTemplate jdbc;

    private String page(String url) throws Exception {
        return mvc.perform(get(url).cookie(new Cookie(IntroController.SEEN, "1"))).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
    }

    @Test
    void noHistoryMeansNoDropsSection() throws Exception {
        assertThat(page("/")).doesNotContain("Bugün ucuzlayanlar").contains("Bütçene göre");
    }

    @Test
    void droppedProductIsListedWithItsRecipe() throws Exception {
        // Somon şimdi 649,95 ₺/kg (V21). Önceki fiyat 849,95 olsun: %24 ucuzladı.
        jdbc.update("""
                INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time)
                SELECT p.id, c.id, 'test', 84995, NULL, '2026-11-18 08:00:00' FROM product p, store_chain c
                WHERE p.external_id = '0H1E' AND c.code = 'carrefour'""");
        String html = page("/");
        assertThat(html).contains("Bugün ucuzlayanlar", "Somon Dilim Hazır", "849,95 ₺", "649,95 ₺/kg", "%24",
                "Bu ürünle: Fırında somon");
    }

    @Test
    void risingPriceIsNotADrop() throws Exception {
        jdbc.update("""
                INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time)
                SELECT p.id, c.id, 'test', 9995, NULL, '2026-11-18 08:00:00' FROM product p, store_chain c
                WHERE p.external_id = '0H1E' AND c.code = 'carrefour'""");
        assertThat(page("/")).doesNotContain("Bugün ucuzlayanlar");
    }

    @Test
    void budgetFilterShowsOnlyFullyPricedRecipesUnderTheLimit() throws Exception {
        String html = page("/tarifler?butce=150");
        assertThat(html).contains("150 ₺ altında tarifler").doesNotContain("malzeme fiyatsız").doesNotContain("Fiyatı yok");
        Matcher m = PRICE_BOX.matcher(html);
        int count = 0;
        while (m.find()) {
            long kurus = Long.parseLong(m.group(1).replace(".", "")) * 100 + Long.parseLong(m.group(2));
            assertThat(kurus).isLessThanOrEqualTo(15000);
            count++;
        }
        assertThat(count).isPositive();
        assertThat(page("/tarifler")).contains("Tüm tarifler");
        // Listede olmayan bütçe yok sayılır.
        assertThat(page("/tarifler?butce=123")).contains("Tüm tarifler").doesNotContain("123 ₺ altında");
    }
}
