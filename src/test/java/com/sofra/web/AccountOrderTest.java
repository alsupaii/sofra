package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrlPattern;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import com.sofra.order.OrderForm;
import java.time.LocalDateTime;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.transaction.annotation.Transactional;

/** Samet 16.10: giriş, hesap açma, ödeme, sipariş; tarifte ürünü açıp çıkarma ve çoğaltma; ayrı Tarifler sayfası. */
@Transactional
class AccountOrderTest extends IntegrationTest {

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

    /** Geçerli sipariş: yalnız saat. Eski formun alanları da gönderilir; sunucu onları okumamalı ve saklamamalı. */
    private MockHttpServletRequestBuilder validOrder(MockHttpSession session) {
        return post("/odeme").session(session).param("teslimat", OrderForm.slots(LocalDateTime.now(
                        java.time.ZoneId.of("Europe/Istanbul"))).get(0))
                .param("adres", "Dudullu Mah. Ataşehir, İstanbul").param("telefon", "0532 123 45 67")
                .param("kartNo", "4242 4242 4242 4242").param("cvc", "123");
    }

    @Test
    void registrationStoresBcryptHashAndTriggerLowercasesEmail() throws Exception {
        registered("  Ayse@Ornek.COM ");
        var row = jdbc.queryForMap("SELECT email, password_hash, default_servings FROM users");
        assertThat(row.get("email")).isEqualTo("ayse@ornek.com");
        assertThat((String) row.get("password_hash")).startsWith("$2a$").doesNotContain("domates123");
        assertThat(row.get("default_servings")).isEqualTo(2);
    }

    @Test
    void duplicateEmailAndShortPasswordShowErrorsNextToTheFields() throws Exception {
        registered("ayse@ornek.com");
        String html = mvc.perform(post("/kayit").param("ad", "Başka").param("eposta", "AYSE@ornek.com")
                .param("sifre", "kisa")).andReturn().getResponse().getContentAsString();
        assertThat(html).contains("Bu e-posta ile hesap var.", "Şifre en az 8 karakter olmalı.");
    }

    @Test
    void loginRejectsWrongPasswordWithoutSayingWhichFieldIsWrong() throws Exception {
        registered("ayse@ornek.com");
        String html = mvc.perform(post("/giris").param("eposta", "ayse@ornek.com").param("sifre", "yanlis-sifre"))
                .andReturn().getResponse().getContentAsString();
        assertThat(html).contains("E-posta ya da şifre yanlış.");
        mvc.perform(post("/giris").param("eposta", "AYSE@ornek.com").param("sifre", "domates123")
                .param("geri", "/odeme")).andExpect(redirectedUrl("/odeme"));
    }

    @Test
    void redirectAfterLoginNeverLeavesTheApp() throws Exception {
        registered("ayse@ornek.com");
        mvc.perform(post("/giris").param("eposta", "ayse@ornek.com").param("sifre", "domates123")
                .param("geri", "https://kotu.example/")).andExpect(redirectedUrl("/hesap"));
        mvc.perform(post("/sepet/evde-var/1").param("geri", "//kotu.example")).andExpect(redirectedUrl("/sepet"));
    }

    @Test
    void checkoutAsksForLoginFirst() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session));
        mvc.perform(get("/odeme").session(session)).andExpect(redirectedUrl("/giris?geri=/odeme"));
    }

    @Test
    void placingAnOrderSavesItemsAndTheTriggerComputesTheTotal() throws Exception {
        MockHttpSession session = registered("ayse@ornek.com");
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").param("kisi", "6").session(session));
        String pay = mvc.perform(get("/odeme").session(session)).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        assertThat(pay).contains("Demo: ödeme yok.", "Siparişi simüle et", "296,98 ₺", "CarrefourSA")
                .doesNotContain("name=\"adres\"", "name=\"telefon\"", "name=\"kartNo\"", "name=\"cvc\"", "cc-number");

        String location = mvc.perform(validOrder(session)).andExpect(redirectedUrlPattern("/siparis/*?yeni=1"))
                .andReturn().getResponse().getRedirectedUrl();

        var order = jdbc.queryForMap("SELECT id, total_kurus, item_count, address, phone, card_last4, status FROM orders");
        Long sum = jdbc.queryForObject("SELECT SUM(line_total_kurus) FROM order_item", Long.class);
        Integer lines = jdbc.queryForObject("SELECT COUNT(*) FROM order_item", Integer.class);
        assertThat(order.get("total_kurus")).isEqualTo(29698L).isEqualTo(sum);
        assertThat(order.get("item_count")).isEqualTo(lines);
        // Konsey kararı 09.11: formda gönderilse bile adres, telefon ve kart saklanmaz
        assertThat(order.get("address")).isNull();
        assertThat(order.get("phone")).isNull();
        assertThat(order.get("card_last4")).isNull();
        assertThat(order.get("status")).isEqualTo("ALINDI");

        String done = mvc.perform(get(location).session(session)).andReturn().getResponse().getContentAsString();
        assertThat(done).contains("Siparişin alındı!", "296,98 ₺", "Etli kuru fasulye (6 kişi)", "teslimat yapılmaz")
                .doesNotContain("4242", "Dudullu", "0532");
        mvc.perform(get("/sepet").session(session)).andExpect(
                org.springframework.test.web.servlet.result.MockMvcResultMatchers.content()
                        .string(org.hamcrest.Matchers.containsString("Sepetin boş")));
        assertThat(mvc.perform(get("/hesap").session(session)).andReturn().getResponse().getContentAsString())
                .contains("Sipariş #" + order.get("id"), "296,98 ₺", "Sipariş alındı");
    }

    @Test
    void unknownSlotIsRejectedAndNoOrderIsWritten() throws Exception {
        MockHttpSession session = registered("ayse@ornek.com");
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session));
        String html = mvc.perform(post("/odeme").session(session).param("teslimat", "Bugün 03:00-05:00"))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        assertThat(html).contains("Bir saat seç.");
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM orders", Integer.class)).isZero();
    }

    @Test
    void deletingTheAccountRemovesTheUserAndAllTheirOrdersOnly() throws Exception {
        MockHttpSession ayse = registered("ayse@ornek.com");
        mvc.perform(post("/sepet/ekle/menemen").session(ayse));
        mvc.perform(validOrder(ayse));
        MockHttpSession ali = registered("ali@ornek.com");
        mvc.perform(post("/sepet/ekle/menemen").session(ali));
        mvc.perform(validOrder(ali));
        assertThat(mvc.perform(get("/hesap").session(ayse)).andReturn().getResponse().getContentAsString())
                .contains("Hesabımı sil", "action=\"/hesap/sil\"");

        mvc.perform(post("/hesap/sil").session(ayse)).andExpect(redirectedUrl("/?hesap=silindi"));

        assertThat(jdbc.queryForList("SELECT email FROM users", String.class)).containsExactly("ali@ornek.com");
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM orders", Integer.class)).isEqualTo(1);
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM order_recipe orc LEFT JOIN orders o ON o.id = orc.order_id "
                + "WHERE o.id IS NULL", Integer.class)).isZero();
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM order_item oi LEFT JOIN orders o ON o.id = oi.order_id "
                + "WHERE o.id IS NULL", Integer.class)).isZero();
        // silinen hesapla giriş olmaz
        assertThat(mvc.perform(post("/giris").param("eposta", "ayse@ornek.com").param("sifre", "domates123"))
                .andReturn().getResponse().getContentAsString()).contains("E-posta ya da şifre yanlış.");
    }

    @Test
    void procedureCancelsOnlyTheOwnersOrder() throws Exception {
        MockHttpSession ayse = registered("ayse@ornek.com");
        mvc.perform(post("/sepet/ekle/menemen").session(ayse));
        mvc.perform(validOrder(ayse));
        long id = jdbc.queryForObject("SELECT id FROM orders", Long.class);

        MockHttpSession other = registered("ali@ornek.com");
        mvc.perform(post("/siparis/" + id + "/iptal").session(other));
        mvc.perform(get("/siparis/" + id).session(other)).andExpect(status().isNotFound());
        assertThat(jdbc.queryForObject("SELECT status FROM orders", String.class)).isEqualTo("ALINDI");

        mvc.perform(post("/siparis/" + id + "/iptal").session(ayse)).andExpect(redirectedUrl("/siparis/" + id));
        assertThat(jdbc.queryForObject("SELECT status FROM orders", String.class)).isEqualTo("IPTAL");
    }

    @Test
    void recipeRowsCanBeOpenedToAddMoreOrMarkAtHome() throws Exception {
        long bean = jdbc.queryForObject("SELECT id FROM ingredient WHERE name = 'Kuru fasulye'", Long.class);
        long paste = jdbc.queryForObject("SELECT id FROM ingredient WHERE name = 'Biber salçası'", Long.class);
        MockHttpSession session = new MockHttpSession();
        String back = "/tarif/etli-kuru-fasulye?kisi=6";
        mvc.perform(post("/sepet/fazla/" + bean).param("yon", "1").param("geri", back).session(session))
                .andExpect(redirectedUrl(back));
        mvc.perform(post("/sepet/evde-var/" + paste).param("geri", back).session(session))
                .andExpect(redirectedUrl(back));
        String html = mvc.perform(get(back).session(session)).andReturn().getResponse().getContentAsString();
        assertThat(html).contains("Kuru Fasulye 1 Kg x2 (1 fazla), 2 su bardağı kullanılır", "2 paket",
                "Evde var dedin.", "Listeye geri al", "Evde var, çıkar");

        // Aynı seçimler sepete de geçer
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").param("kisi", "6").session(session));
        assertThat(mvc.perform(get("/sepet").session(session)).andReturn().getResponse().getContentAsString())
                .contains("x2 (1 fazla)").doesNotContain("Tat Tatlı Biber Salçası Cam 550 Gr");

        mvc.perform(post("/sepet/fazla/" + bean).param("yon", "-1").session(session));
        assertThat(mvc.perform(get(back).session(session)).andReturn().getResponse().getContentAsString())
                .contains("Kuru Fasulye 1 Kg, 2 su bardağı kullanılır");
    }

    @Test
    void allRecipesHaveTheirOwnPageAndExploreKeepsOnlyTheCarousel() throws Exception {
        String list = mvc.perform(get("/tarifler")).andExpect(status().isOk()).andReturn().getResponse()
                .getContentAsString();
        assertThat(list.split("class=\"tile\"", -1)).hasSize(59);
        assertThat(list).contains("Tüm tarifler", "Menemen", "Ramen");
        String explore = mvc.perform(get("/").cookie(new jakarta.servlet.http.Cookie("sofra_tanitim", "1"))).andReturn().getResponse().getContentAsString();
        assertThat(explore).contains("data-carousel", "href=\"/tarifler\"").doesNotContain("menu__row");
    }

    @Test
    void loggedInUsersDefaultServingsOpenRecipes() throws Exception {
        MockHttpSession session = registered("ayse@ornek.com");
        assertThat(mvc.perform(get("/tarif/etli-kuru-fasulye").session(session)).andReturn().getResponse()
                .getContentAsString()).contains("2</b> kişi");
    }

    @Test
    void formPostFromAnotherSiteIsRefused() throws Exception {
        mvc.perform(post("/sepet/ekle/menemen").header("Origin", "https://kotu.example").header("Host", "localhost"))
                .andExpect(status().isForbidden());
    }
}
