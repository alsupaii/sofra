package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.MockMvc;

/**
 * 19.11.2026 fiyat yenilemesinde bazı malzemeler hiçbir markette kalmadı. Fırında somonun kartı yalnız sarımsağın
 * fiyatını (2,20 ₺) gösteriyordu; kart eksik malzemeyi söylemiyordu. Kart artık fiyatsız malzeme sayısını yazar.
 * V21 (20.11) somonu yeniden fiyatladı; örnek tarif ramen (susam yağı ve soya filizi hâlâ hiçbir markette yok).
 */
class UnpricedOnCardTest extends IntegrationTest {

    private static final Cookie SEEN = new Cookie(IntroController.SEEN, "1");

    @Autowired
    MockMvc mvc;

    private String page(String url, String lang) throws Exception {
        return mvc.perform(get(url).cookie(new Cookie(SettingsController.LANG, lang), SEEN)).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
    }

    /** Kartın HTML'i: tarif bağlantısından sonraki ilk kapanan li'ye kadar. */
    private static String card(String html, String slug) {
        int start = html.indexOf("/tarif/" + slug + "\"");
        assertThat(start).as(slug).isNotNegative();
        return html.substring(start, html.indexOf("</li>", start));
    }

    @Test
    void listCardSaysHowManyItemsAreUnpriced() throws Exception {
        String html = page("/tarifler", "tr");
        assertThat(card(html, "ramen")).contains("2 malzeme fiyatsız, toplama girmedi");
        assertThat(card(html, "hamsi-tava")).doesNotContain("fiyatsız");
        assertThat(card(html, "firinda-somon")).doesNotContain("fiyatsız");
    }

    @Test
    void exploreCardSaysHowManyItemsAreUnpriced() throws Exception {
        String html = page("/", "tr");
        assertThat(card(html, "ramen")).contains("2 malzeme fiyatsız, toplama girmedi");
        assertThat(card(html, "hamsi-tava")).doesNotContain("fiyatsız");
    }

    @Test
    void englishCardSaysItToo() throws Exception {
        assertThat(card(page("/tarifler", "en"), "ramen")).contains("2 unpriced, not in total");
    }
}
