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

/**
 * Döngü 3: Keşfet ve Tüm tarifler sayfasının giriş cümlesi tek mağaza adı yazmasın, tarifler birden çok mağazadan
 * fiyat alıyorsa. Tohum verisinde 58 tarif yedi mağazadan fiyat alır (19.11.2026 yenilemesi, V20); seçili
 * mağaza CarrefourSA önce yazılır, gerisi ada göre sıralanır.
 */
@Transactional
class StoreLedeTest extends IntegrationTest {

    private static final Cookie TR = new Cookie(SettingsController.LANG, "tr");
    private static final Cookie EN = new Cookie(SettingsController.LANG, "en");
    private static final Cookie SEEN = new Cookie(IntroController.SEEN, "1");

    @Autowired
    MockMvc mvc;
    @Autowired
    JdbcTemplate jdbc;

    private String page(String url, Cookie lang) throws Exception {
        return mvc.perform(get(url).cookie(lang, SEEN)).andExpect(status().isOk()).andReturn().getResponse()
                .getContentAsString();
    }

    /** Yalnız CarrefourSA fiyatı kalır (yalnız sofra_test, işlem sonunda geri alınır). */
    private void keepOnlyCarrefourPrices() {
        jdbc.update("DELETE FROM price_snapshot WHERE chain_id <> (SELECT id FROM store_chain WHERE code = 'carrefour')");
    }

    @Test
    void listLedeNamesEveryStoreWhenRecipesSpanStores() throws Exception {
        String html = page("/tarifler", TR);
        assertThat(html).contains("Fiyatlar şu mağazalardan: CarrefourSA + A101 + BİM + Hakmar + Migros + Tarım Kredi + ŞOK.");
        assertThat(html).doesNotContain("Fiyatlar CarrefourSA mağazasından");
    }

    @Test
    void exploreLedeNamesEveryStoreWhenRecipesSpanStores() throws Exception {
        String html = page("/", TR);
        assertThat(html).contains("Malzemeler CarrefourSA + A101 + BİM + Hakmar + Migros + Tarım Kredi + ŞOK fiyatıyla sepete gelir.");
        assertThat(html).doesNotContain("Malzemeler CarrefourSA fiyatıyla");
    }

    @Test
    void englishLedesNameEveryStore() throws Exception {
        assertThat(page("/tarifler", EN)).contains("Prices from these stores: CarrefourSA + A101 + BİM + Hakmar + Migros + Tarım Kredi + ŞOK.")
                .doesNotContain("Prices from CarrefourSA.");
        assertThat(page("/", EN)).contains("at CarrefourSA + A101 + BİM + Hakmar + Migros + Tarım Kredi + ŞOK prices.");
    }

    @Test
    void ledesKeepTheOldWordingWhenOnlyOneStoreIsUsed() throws Exception {
        keepOnlyCarrefourPrices();
        assertThat(page("/tarifler", TR)).contains("Fiyatlar CarrefourSA mağazasından.")
                .doesNotContain("Fiyatlar şu mağazalardan", "+ Tarım Kredi");
        assertThat(page("/", TR)).contains("Malzemeler CarrefourSA fiyatıyla sepete gelir.");
        assertThat(page("/tarifler", EN)).contains("Prices from CarrefourSA.");
    }
}
