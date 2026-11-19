package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.cookie;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

/** uygulama ilk açılışta kendini tanıtsın; sporcu tarifleri olsun; fiyat tek mağazadan gelsin. */
@Transactional
class IntroTest extends IntegrationTest {

    @Autowired
    MockMvc mvc;

    @Test
    void firstOpenGoesToTheIntro() throws Exception {
        mvc.perform(get("/")).andExpect(redirectedUrl("/tanitim"));
        mvc.perform(get("/").cookie(new Cookie(IntroController.SEEN, "1"))).andExpect(status().isOk());
    }

 /** giriş yapılmadıysa uygulama her açılışta tanıtımla başlasın. */
    @Test
    void everyAppOpenWithoutLoginStartsWithTheIntro() throws Exception {
        // tanıtım çerezi oturum çerezi: pencere kapanınca silinir (Max-Age yok)
        mvc.perform(post("/tanitim").param("atla", "1")).andExpect(cookie().maxAge(IntroController.SEEN, -1));
        // masaüstü kısayolu /ac adresini açar: giriş yoksa tanıtım, çerez olsa bile
        mvc.perform(get("/ac").cookie(new Cookie(IntroController.SEEN, "1"))).andExpect(redirectedUrl("/tanitim"));
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/kayit").session(session).param("ad", "Ayşe").param("eposta", "intro@ornek.com")
                .param("sifre", "domates123").param("kisi", "2")).andExpect(redirectedUrl("/hesap"));
        mvc.perform(get("/ac").session(session)).andExpect(redirectedUrl("/"));
        mvc.perform(get("/").session(session)).andExpect(status().isOk());
    }

    @Test
    void introAsksSamets3QuestionsAndOffersGoals() throws Exception {
        String html = mvc.perform(get("/tanitim")).andExpect(status().isOk()).andReturn().getResponse()
                .getContentAsString();
        assertThat(html).contains("Acıktın mı?", "Sağlıklı mı olsun?", "Ne yapacağını bilmiyor musun?",
                "Etli", "Sporcu", "Fark etmez", "Kaç kişi", "CarrefourSA", "intro--a");
    }

    @Test
    void finishingTheIntroRemembersServingsAndOpensTheChosenGoal() throws Exception {
        mvc.perform(post("/tanitim").param("hedef", "sporcu").param("kisi", "2"))
                .andExpect(redirectedUrl("/tarifler?hedef=sporcu"))
                .andExpect(cookie().value(IntroController.SEEN, "1"))
                .andExpect(cookie().value(IntroController.SERVINGS, "2"));
        String html = mvc.perform(get("/tarif/etli-kuru-fasulye").cookie(new Cookie(IntroController.SERVINGS, "2")))
                .andReturn().getResponse().getContentAsString();
        assertThat(html).contains("2</b> kişi");
    }

    @Test
    void skippingOrBadAnswersStillEndTheIntroSafely() throws Exception {
        mvc.perform(post("/tanitim").param("atla", "1")).andExpect(redirectedUrl("/"))
                .andExpect(cookie().value(IntroController.SEEN, "1"));
        mvc.perform(post("/tanitim").param("hedef", "<script>").param("kisi", "99")).andExpect(redirectedUrl("/"))
                .andExpect(cookie().value(IntroController.SERVINGS, "12"));
    }

    @Test
    void recipesCanBeFilteredByGoal() throws Exception {
        String html = mvc.perform(get("/tarifler").param("hedef", "sporcu")).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        assertThat(html.split("class=\"tile\"", -1)).hasSize(11);
        assertThat(html).contains("Bulgurlu tavuk", "Fit nugget", "Protein dolu puding", "aria-current=\"true\"")
                .doesNotContain(">Etli kuru fasulye<");
        assertThat(mvc.perform(get("/tarifler")).andReturn().getResponse().getContentAsString()
                .split("class=\"tile\"", -1)).hasSize(59);
    }

    @Test
    void sportsRecipesArePricedFromTheStore() throws Exception {
        String html = mvc.perform(get("/tarif/protein-dolu-puding")).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        assertThat(html).contains("Carrefour Kakao 100 Gr", "Duru Chia Tohumu 80 Gr", "Yerli Muz, tartıyla 200 g",
                "Tarifin aslı: yemek.com").doesNotContain("Fiyatı yok");
        assertThat(mvc.perform(get("/tarif/fit-nugget")).andReturn().getResponse().getContentAsString())
                .contains("Yulaf Ezmesi", "köri");
    }

    /** Fiyat sözü doğru olsun: seçili mağaza önce, satmıyorsa başka mağaza ve adı. "Tek mağazaya bağlı" yok. */
    @Test
    void priceWordingMatchesTheFallbackRule() throws Exception {
        Cookie en = new Cookie(SettingsController.LANG, "en");
        String tr = mvc.perform(get("/tanitim")).andReturn().getResponse().getContentAsString();
        assertThat(tr).contains("Her malzeme <b>CarrefourSA</b> fiyatıyla sepetine gelir.",
                "O mağazada yoksa fiyatı başka mağazadan gelir ve adı yazılır.");
        String enHtml = mvc.perform(get("/tanitim").cookie(en)).andReturn().getResponse().getContentAsString();
        assertThat(enHtml).contains("Each ingredient goes to your cart at <b>CarrefourSA</b> prices.",
                "If that store does not sell it, the price comes from another store and its name is shown.");
        String credits = mvc.perform(get("/gorseller").cookie(new Cookie(IntroController.SEEN, "1")))
                .andReturn().getResponse().getContentAsString();
        assertThat(credits).contains("Her malzeme seçili mağazanın fiyatıyla yazılır.",
                "O mağaza satmıyorsa fiyat satan başka bir mağazadan gelir ve mağazanın adı yazılır.")
                .doesNotContain("tek mağazaya bağlıdır");
        String creditsEn = mvc.perform(get("/gorseller").cookie(en, new Cookie(IntroController.SEEN, "1")))
                .andReturn().getResponse().getContentAsString();
        assertThat(creditsEn).contains("Each ingredient is priced at the selected store.",
                "the price comes from another store that does, and that store is named.")
                .doesNotContain("connects to one store");
    }
}
