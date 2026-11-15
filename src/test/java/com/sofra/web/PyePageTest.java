package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import jakarta.servlet.http.Cookie;
import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.MockMvc;

/** Konsey kararı 10.11: PYE için PWA katmanı ve her bölümü canlı ekrana bağlanan "Nasıl yapıldı" sayfası. */
class PyePageTest extends IntegrationTest {

    @Autowired
    MockMvc mvc;

    private String body(String url) throws Exception {
        return mvc.perform(get(url).cookie(new Cookie(IntroController.SEEN, "1"))).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString(StandardCharsets.UTF_8);
    }

    @Test
    void pyePageLinksEveryTopicToALiveScreen() throws Exception {
        assertThat(body("/pye")).contains("PWA", "Gestalt", "Mayer", "CLIP", "Termux", "Python programı çizdi",
                "href=\"/sepet\"", "href=\"/tarifler\"", "href=\"/gorseller\"", "href=\"/health\"", "href=\"/offline.html\"")
                .contains("Bu bir SPA (tek sayfa uygulaması) değildir");
    }

    @Test
    void everyPageDeclaresTheManifestAndLinksThePyePage() throws Exception {
        assertThat(body("/tarifler")).contains("rel=\"manifest\" href=\"/manifest.json\"", "href=\"/pye\"");
    }

    @Test
    void pwaFilesAreServed() throws Exception {
        assertThat(body("/manifest.json")).contains("\"display\": \"standalone\"", "sofra-192.png");
        assertThat(body("/sw.js")).contains("Sayfalar (HTML) hiç önbelleğe girmez").doesNotContain("/tarif/");
        assertThat(body("/offline.html")).contains("İnternet bağlantısı yok");
    }
}
