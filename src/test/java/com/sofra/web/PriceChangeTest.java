package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

/** Fiyat yenilenince eski satır geçmiş olarak kalır. Tarif sayfası aynı ürünlerin bir önceki fiyatına göre farkı yazar. */
@Transactional
class PriceChangeTest extends IntegrationTest {

    @Autowired
    MockMvc mvc;

    @Autowired
    JdbcTemplate jdbc;

    private String page(String url) throws Exception {
        return mvc.perform(get(url).cookie(new Cookie(IntroController.SEEN, "1"))).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
    }

    @Test
    void noHistoryMeansNoChangeLine() throws Exception {
        assertThat(page("/tarif/firinda-somon")).doesNotContain("fiyatlarına göre");
    }

    @Test
    void recipeShowsChangeAgainstPreviousPrice() throws Exception {
        // Somon şimdi 649,95 ₺/kg (V21). Bir gün önce 609,95 ₺/kg olsun. 400 g: 243,98 -> 259,98 = +16,00 ₺.
        jdbc.update("""
                INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time)
                SELECT p.id, c.id, 'test', 60995, NULL, '2026-11-18 08:00:00' FROM product p, store_chain c
                WHERE p.external_id = '0H1E' AND c.code = 'carrefour'""");
        assertThat(page("/tarif/firinda-somon")).contains("18.11.2026 fiyatlarına göre +16,00 ₺").contains("change--up");
        // Fiyatı olan ama geçmişi olmayan tarif etkilenmez.
        assertThat(page("/tarif/hamsi-tava")).doesNotContain("fiyatlarına göre");
    }
}
