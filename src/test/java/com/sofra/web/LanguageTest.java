package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.cookie;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrlPattern;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import com.sofra.domain.Lang;
import com.sofra.domain.Money;
import com.sofra.domain.Product;
import com.sofra.domain.Quantity;
import com.sofra.domain.Recipe;
import com.sofra.order.OrderForm;
import com.sofra.recipe.RecipeRepository;
import jakarta.servlet.http.Cookie;
import java.time.LocalDateTime;
import java.util.List;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

/** Ayarlar ekranı; İngilizcede her şey çevrilir; koyu tema; varsayılan kişi sayısı. */
@Transactional
class LanguageTest extends IntegrationTest {

    private static final Cookie SEEN = new Cookie(IntroController.SEEN, "1");
    private static final Cookie EN = new Cookie(SettingsController.LANG, "en");
    private static final Pattern TURKISH = Pattern.compile("[ğüşıöçĞÜŞİÖÇ]");

    @Autowired
    MockMvc mvc;
    @Autowired
    JdbcTemplate jdbc;
    @Autowired
    RecipeRepository recipes;

    private String page(String url, Cookie... cookies) throws Exception {
        return mvc.perform(get(url).cookie(cookies)).andExpect(status().isOk()).andReturn().getResponse()
                .getContentAsString();
    }

    /**
     * Ekranda görünen Türkçe harfler. Görünmeyen HTML yorumu, mağazanın ürün adları (mağaza verisi, çevrilmez),
     * zincirlerin adları (özel ad: "Tarım Kredi", "BİM", "ŞOK"; Konsey 10.11 satırda mağaza adı yazar) ve
     * dil seçicideki "Türkçe" düğmesi (dilin kendi adı) sayılmaz.
     */
    private List<String> turkishLeft(String html) {
        // value="..." ekranda görünmez: teslimat saati sipariş kaydı için Türkçe gönderilir
        String visible = html.replaceAll("(?s)<!--.*?-->", "").replaceAll("value=\"[^\"]*\"", "")
                .replace(">Türkçe<", "><");
        List<String> names = new java.util.ArrayList<>();
        jdbc.query("SELECT id, title, pack_label, sold_by_weight FROM product", rs -> {
            var p = new Product(rs.getLong(1), rs.getString(2), rs.getString(3), rs.getBoolean(4));
            names.add(p.title());
            names.add(p.displayTitle());
        });
        jdbc.query("SELECT name FROM store_chain", rs -> {
            names.add(rs.getString(1));
        });
        names.sort(java.util.Comparator.comparingInt(String::length).reversed());
        for (String name : names) {
            visible = visible.replace(name, "");
        }
        return visible.lines().filter(l -> TURKISH.matcher(l).find()).map(String::strip).toList();
    }

    @Test
    void settingsPageOffersLanguageThemeServingsSoundAndIntro() throws Exception {
        String html = page("/ayarlar", SEEN);
        assertThat(html).contains("Ayarlar", "Dil", "Türkçe", "English", "Tema", "Sistem", "Açık", "Koyu",
                "Varsayılan kişi sayısı", "Ses efektleri", "data-sound-toggle", "Tanıtımı yeniden göster",
                "href=\"/tanitim\"", "aria-pressed=\"true\" lang=\"tr\"");
        // her sayfanın üst çubuğunda ayarlar düğmesi var
        assertThat(page("/tarifler", SEEN)).contains("href=\"/ayarlar\"", "gear-six");
    }

    @Test
    void choosingEnglishSetsACookieAndEveryScreenSpeaksEnglish() throws Exception {
        mvc.perform(post("/ayarlar/dil").param("dil", "en")).andExpect(redirectedUrl("/ayarlar"))
                .andExpect(cookie().value(SettingsController.LANG, "en"))
                .andExpect(cookie().maxAge(SettingsController.LANG, 365 * 24 * 60 * 60));
        for (String url : List.of("/", "/tarifler", "/tarifler?hedef=balik", "/tarifler?hedef=sporcu",
                "/tarif/kisir", "/tarif/etli-kuru-fasulye", "/tarif/arnavut-cigeri", "/tarif/firinda-uskumru",
                "/gorseller", "/ayarlar", "/giris", "/kayit", "/hesap", "/sepet")) {
            String html = page(url, SEEN, EN);
            assertThat(html).as(url).contains("<html lang=\"en\"");
            assertThat(turkishLeft(html)).as(url).isEmpty();
        }
        assertThat(turkishLeft(page("/tanitim", EN))).isEmpty();
        assertThat(page("/tarifler?hedef=balik", SEEN, EN)).contains("Fish recipes", "Baked Salmon", "Tuna Pasta");
        assertThat(page("/tarif/kisir", SEEN, EN)).contains("Kisir Bulgur Salad", "Fine bulgur", "Parsley",
                "No price", "Have it, remove", "Shopping list", "Method", "Add the paste and olive oil.");
        // Türkçe hâlâ varsayılan
        assertThat(page("/tarif/kisir", SEEN)).contains("<html lang=\"tr\"", "Kısır", "İnce bulgur", "Yapılışı");
    }

    @Test
    void everyRecipeAndIngredientHasAnEnglishTextWithTheSameSteps() {
        List<Recipe> tr = recipes.findAll(Lang.TR);
        List<Recipe> en = recipes.findAll(Lang.EN);
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM recipe WHERE title_en IS NULL OR method_text_en IS NULL",
                Integer.class)).isZero();
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM ingredient WHERE name_en IS NULL", Integer.class)).isZero();
        for (int i = 0; i < tr.size(); i++) {
            Recipe t = tr.get(i);
            Recipe e = en.get(i);
            assertThat(e.slug()).isEqualTo(t.slug());
            assertThat(e.steps()).as(t.slug()).hasSameSizeAs(t.steps());
            assertThat(e.lines()).as(t.slug()).hasSameSizeAs(t.lines());
            assertThat(String.join(" ", e.steps()) + e.title()).as(t.slug()).doesNotContainPattern(TURKISH.pattern());
            for (var line : e.lines()) {
                assertThat(line.ingredient().name() + " " + line.quantityText(Lang.EN)).as(t.slug())
                        .doesNotContainPattern(TURKISH.pattern());
            }
        }
    }

    @Test
    void unitsAndMoneyAreWrittenTheEnglishWay() {
        assertThat(new Quantity(2, "su bardağı").text(Lang.EN)).isEqualTo("2 cups");
        assertThat(new Quantity(1, "su bardağı").text(Lang.EN)).isEqualTo("1 cup");
        assertThat(new Quantity(0.5, "çay kaşığı").text(Lang.EN)).isEqualTo("½ tsp");
        assertThat(new Quantity(2, "adet orta boy").times(7.0 / 6).text(Lang.EN)).isEqualTo("2½ medium");
        assertThat(new Quantity(3, "diş").text(Lang.EN)).isEqualTo("3 cloves");
        assertThat(new Quantity(2, "su bardağı").text()).isEqualTo("2 su bardağı");
        assertThat(Money.ofKurus(123456789).format(Lang.EN)).isEqualTo("₺1,234,567.89");
        assertThat(Money.ofKurus(123456789).format()).isEqualTo("1.234.567,89 ₺");
        assertThat(OrderForm.slotText("Yarın 10:00-12:00", Lang.EN)).isEqualTo("Tomorrow 10:00-12:00");
    }

    @Test
    void darkThemeIsChosenInSettingsAndSystemThemeAddsNoAttribute() throws Exception {
        assertThat(page("/tarifler", SEEN)).doesNotContain("data-theme");
        mvc.perform(post("/ayarlar/tema").param("tema", "koyu")).andExpect(redirectedUrl("/ayarlar"))
                .andExpect(cookie().value(SettingsController.THEME, "koyu"));
        assertThat(page("/tarifler", SEEN, new Cookie(SettingsController.THEME, "koyu"))).contains("data-theme=\"koyu\"");
        assertThat(page("/tarifler", SEEN, new Cookie(SettingsController.THEME, "<script>"))).doesNotContain("data-theme");
        mvc.perform(post("/ayarlar/tema").param("tema", "mor")).andExpect(cookie().value(SettingsController.THEME, "sistem"));
    }

    @Test
    void defaultServingsFromSettingsOpenRecipes() throws Exception {
        mvc.perform(post("/ayarlar/kisi").param("kisi", "5")).andExpect(redirectedUrl("/ayarlar"))
                .andExpect(cookie().value(IntroController.SERVINGS, "5"));
        Cookie five = new Cookie(IntroController.SERVINGS, "5");
        assertThat(page("/tarif/menemen", SEEN, five)).contains("5</b> kişi");
        assertThat(page("/ayarlar", SEEN, five)).contains("5</b> kişi");
        mvc.perform(post("/ayarlar/kisi").param("kisi", "99")).andExpect(cookie().value(IntroController.SERVINGS, "12"));
    }

    @Test
    void anOrderPlacedInEnglishIsStoredInTurkishAndShownInEitherLanguage() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/kayit").session(session).cookie(EN).param("ad", "Ann").param("eposta", "ann@example.com")
                .param("sifre", "domates123").param("kisi", "2")).andExpect(redirectedUrl("/hesap"));
        mvc.perform(post("/sepet/ekle/menemen").session(session).cookie(EN).param("kisi", "2"));
        String checkout = mvc.perform(get("/odeme").session(session).cookie(EN)).andReturn().getResponse()
                .getContentAsString();
        assertThat(checkout).contains("Order (demo)", "Simulate order", "Menemen, 2 people").doesNotContain(">Bugün", ">Yarın");
        assertThat(turkishLeft(checkout)).isEmpty();
        String slot = OrderForm.slots(LocalDateTime.now(java.time.ZoneId.of("Europe/Istanbul"))).get(0);
        mvc.perform(post("/odeme").session(session).cookie(EN).param("teslimat", slot))
                .andExpect(redirectedUrlPattern("/siparis/*"));
        assertThat(jdbc.queryForList("SELECT ingredient_name FROM order_item", String.class)).contains("Domates", "Sivri biber");
        long id = jdbc.queryForObject("SELECT id FROM orders", Long.class);
        String en = mvc.perform(get("/siparis/" + id).session(session).cookie(EN)).andReturn().getResponse()
                .getContentAsString();
        assertThat(en).contains("Order #" + id, "Tomato", "Green pepper", "Menemen (2 people)").doesNotContain("Bugün", "Yarın");
        assertThat(turkishLeft(en)).isEmpty();
        String tr = mvc.perform(get("/siparis/" + id).session(session)).andReturn().getResponse().getContentAsString();
        assertThat(tr).contains("Sipariş #" + id, "Domates", "Menemen (2 kişi)");
    }

    @Test
    void wrongInputShowsEnglishErrors() throws Exception {
        String html = mvc.perform(post("/kayit").cookie(EN).param("ad", "").param("eposta", "x").param("sifre", "1"))
                .andReturn().getResponse().getContentAsString();
        assertThat(html).contains("Write your name", "Write a valid email", "at least 8 characters");
        assertThat(mvc.perform(post("/giris").cookie(EN).param("eposta", "a@b.co").param("sifre", "nope"))
                .andReturn().getResponse().getContentAsString()).contains("Wrong email or password.");
    }
}
