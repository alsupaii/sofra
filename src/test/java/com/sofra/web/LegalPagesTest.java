package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import com.sofra.domain.Recipe;
import jakarta.servlet.http.Cookie;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.MockMvc;

/** Konsey kararı 09.11: KVKK aydınlatma metni, çerez bilgisi, kullanım koşulları ve altbilgi bağlantıları. */
class LegalPagesTest extends IntegrationTest {

    private static final Cookie SEEN = new Cookie(IntroController.SEEN, "1");

    @Autowired
    MockMvc mvc;

    private String page(String url, Cookie... cookies) throws Exception {
        var request = get(url);
        if (cookies.length > 0) {
            request.cookie(cookies);
        }
        return mvc.perform(request).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
    }

    @Test
    void privacyNoticeNamesTheControllerTheDataAndTheRights() throws Exception {
        assertThat(page("/gizlilik")).contains("Aydınlatma Metni", "Samet Can Oruç", "mailto:sametcannoruc@gmail.com",
                "md.5/2-c", "KVKK md.11", "Hesabımı sil", "Adres, telefon ve kart bilgisi istemeyiz", "30 gün");
    }

    @Test
    void cookiePageListsEveryCookieTheAppSets() throws Exception {
        assertThat(page("/cerezler")).contains("JSESSIONID", IntroController.SEEN, IntroController.SERVINGS,
                SettingsController.THEME, SettingsController.LANG, "sofra-ses", "Reklam, analiz ya da izleme çerezi yoktur");
    }

    @Test
    void termsSayDemoNoSaleNotAffiliatedAndHowToReportContent() throws Exception {
        assertThat(page("/kosullar")).contains("ticari değildir", "Markete gitmez", "bağlantılı değildir",
                "Tıbbi ya da beslenme tavsiyesi değildir", "İçeriği hemen kaldırırız").doesNotContain("48 saat");
    }

    @Test
    void everyPageFooterLinksTheLegalPagesAndTheContactEmail() throws Exception {
        for (String url : List.of("/", "/tarifler", "/gorseller", "/sepet")) {
            assertThat(page(url, SEEN)).as(url).contains("href=\"/gizlilik\"", "href=\"/cerezler\"", "href=\"/kosullar\"",
                    "href=\"mailto:sametcannoruc@gmail.com\"");
        }
        assertThat(page("/", SEEN, new Cookie(SettingsController.LANG, "en"))).contains("Privacy (KVKK)", "Terms of use");
        assertThat(page("/gizlilik", new Cookie(SettingsController.LANG, "en"))).contains("This page is in Turkish");
    }

    @Test
    void licenseLinksPointToTheCreativeCommonsDeeds() {
        assertThat(photo("CC BY-SA 4.0").photoLicenseUrl()).isEqualTo("https://creativecommons.org/licenses/by-sa/4.0/");
        assertThat(photo("CC BY 2.0").photoLicenseUrl()).isEqualTo("https://creativecommons.org/licenses/by/2.0/");
        assertThat(photo("CC0").photoLicenseUrl()).isEqualTo("https://creativecommons.org/publicdomain/zero/1.0/");
        assertThat(photo("CC BY-NC-SA 2.0").photoLicenseUrl()).isEqualTo("https://creativecommons.org/licenses/by-nc-sa/2.0/");
        assertThat(photo("Public domain").photoLicenseUrl()).isEqualTo("https://creativecommons.org/publicdomain/mark/1.0/");
        assertThat(photo("Pexels").photoLicenseUrl()).isNull();
        assertThat(photo(null).photoLicenseUrl()).isNull();
    }

    private static Recipe photo(String license) {
        return new Recipe(1, "s", "t", 1, 1, List.of(), null, null, "s.jpg", "a", license, "u", List.of());
    }
}
