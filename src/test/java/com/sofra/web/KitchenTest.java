package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

/** Mutfağım: favori, pişirdim damgası ve rozet, haftalık menü ve bütçe, menüyü sepete ekleme. */
@Transactional
class KitchenTest extends IntegrationTest {

    @Autowired
    MockMvc mvc;

    @Autowired
    JdbcTemplate jdbc;

    private MockHttpSession registered(String email) throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/kayit").session(session).param("ad", "Ayşe").param("eposta", email)
                .param("sifre", "domates123").param("kisi", "2")).andExpect(redirectedUrl("/hesap"));
        return session;
    }

    private String page(String url, MockHttpSession session) throws Exception {
        var req = get(url).cookie(new Cookie(IntroController.SEEN, "1"));
        if (session != null) {
            req = req.session(session);
        }
        return mvc.perform(req).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
    }

    @Test
    void guestSeesLoginPromptAndActionsGoToLogin() throws Exception {
        assertThat(page("/mutfagim", null)).contains("Mutfağın burada");
        assertThat(page("/tarif/firinda-somon", null)).contains("Favori ve menü için giriş yap", "Pişirme modu")
                .doesNotContain("Favorilere ekle");
        mvc.perform(post("/mutfak/favori/firinda-somon")).andExpect(redirectedUrl("/giris?geri=%2Ftarif%2Ffirinda-somon"));
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM favorite", Integer.class)).isZero();
    }

    @Test
    void favoriteTogglesAndShowsInKitchen() throws Exception {
        MockHttpSession me = registered("fav@ornek.com");
        assertThat(page("/tarif/firinda-somon", me)).contains("Favorilere ekle");
        mvc.perform(post("/mutfak/favori/firinda-somon").session(me)).andExpect(redirectedUrl("/tarif/firinda-somon"));
        assertThat(page("/tarif/firinda-somon", me)).contains("Favorilerde", "pill--on");
        assertThat(page("/mutfagim", me)).contains("Fırında somon").doesNotContain("Henüz favori yok");
        mvc.perform(post("/mutfak/favori/firinda-somon").session(me));
        assertThat(page("/mutfagim", me)).contains("Henüz favori yok");
    }

    @Test
    void cookedStampsCountAndEarnBadges() throws Exception {
        MockHttpSession me = registered("pisir@ornek.com");
        mvc.perform(post("/mutfak/pisirdim/firinda-somon").session(me).param("geri", "/tarif/firinda-somon?kisi=2"))
                .andExpect(redirectedUrl("/tarif/firinda-somon?kisi=2"));
        mvc.perform(post("/mutfak/pisirdim/firinda-somon").session(me));
        assertThat(page("/tarif/firinda-somon", me)).contains("2 kez pişirdin");
        String kitchen = page("/mutfagim", me);
        assertThat(kitchen).contains("1 tarif, toplam 2 kez pişirdin.");
        // Fırında somon balık ve sporcu etiketli: bu iki rozet kazanılır, vegan kazanılmaz.
        assertThat(kitchen).containsPattern("badge badge--earned\">(?:(?!</li>).)*1 tarif</li>")
                .containsPattern("badge badge--earned\">(?:(?!</li>).)*İlk Balık</li>")
                .containsPattern("badge badge--line\">İlk Vegan");
    }

    @Test
    void weeklyMenuTotalsBudgetAndGoesToCart() throws Exception {
        MockHttpSession me = registered("menu@ornek.com");
        mvc.perform(post("/mutfak/menu/mercimek-corbasi").session(me).param("gun", "1"));
        mvc.perform(post("/mutfak/menu/firinda-somon").session(me).param("gun", "2"));
        mvc.perform(post("/mutfak/menu/firinda-somon").session(me).param("gun", "9")).andExpect(status().isBadRequest());
        assertThat(page("/tarif/firinda-somon", me)).contains("Menüde: Sal");
        String kitchen = page("/mutfagim", me);
        assertThat(kitchen).contains("2 akşam · ", "Mercimek çorbası", "Fırında somon", "Boş. Tariflerden ekle");

        mvc.perform(post("/mutfak/butce").session(me).param("lira", "10")).andExpect(redirectedUrl("/mutfagim"));
        assertThat(page("/mutfagim", me)).contains("Bütçeyi ").contains(" aştın (10 ₺).");
        mvc.perform(post("/mutfak/butce").session(me).param("lira", "5000"));
        assertThat(page("/mutfagim", me)).contains("Bütçeden ").contains(" kaldı (5000 ₺).");

        mvc.perform(post("/mutfak/menu/sepete").session(me)).andExpect(redirectedUrl("/sepet"));
        assertThat(page("/sepet", me)).contains("Mercimek çorbası", "Fırında somon");

        mvc.perform(post("/mutfak/menu/cikar/1").session(me));
        assertThat(page("/mutfagim", me)).contains("1 akşam · ").doesNotContain("Mercimek çorbası");
    }

    @Test
    void deletingTheAccountDeletesKitchenRows() throws Exception {
        MockHttpSession me = registered("sil@ornek.com");
        mvc.perform(post("/mutfak/favori/firinda-somon").session(me));
        mvc.perform(post("/mutfak/pisirdim/firinda-somon").session(me));
        mvc.perform(post("/mutfak/menu/firinda-somon").session(me).param("gun", "3"));
        mvc.perform(post("/mutfak/butce").session(me).param("lira", "1500"));
        mvc.perform(post("/hesap/sil").session(me)).andExpect(redirectedUrl("/?hesap=silindi"));
        for (String table : new String[] {"favorite", "cooked", "menu_day", "kitchen_budget"}) {
            assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM " + table, Integer.class)).as(table).isZero();
        }
    }
}
