package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.sofra.IntegrationTest;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.MockMvc;

/** Tabak tüneli: sayfa yerel betiği yükler (CSP), veri uç noktası fiyatlı tabakları verir. */
class TunnelTest extends IntegrationTest {

    @Autowired
    MockMvc mvc;

    @Test
    void pageLoadsLocalModuleAndNoThirdPartyScript() throws Exception {
        String html = mvc.perform(get("/tunel")).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        assertThat(html).contains("Tabak tüneli", "src=\"/js/tunel.js\"", "data-tcard").doesNotContain("cdn.jsdelivr", "googleapis");
    }

    @Test
    void dataHasEveryPhotoRecipeWithItsPrice() throws Exception {
        String json = mvc.perform(get("/tunel/veri").cookie(new Cookie(IntroController.SERVINGS, "2")))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        JsonNode all = new ObjectMapper().readTree(json);
        assertThat(all.size()).isGreaterThanOrEqualTo(50);
        JsonNode somon = null;
        for (JsonNode n : all) {
            assertThat(n.get("photo").asText()).startsWith("/img/recipes/");
            if (n.get("slug").asText().equals("firinda-somon")) {
                somon = n;
            }
        }
        assertThat(somon).isNotNull();
        assertThat(somon.get("servings").asInt()).isEqualTo(2);
        assertThat(somon.get("price").asText()).endsWith(" ₺");
    }

    @Test
    void exploreLinksToTheTunnel() throws Exception {
        String html = mvc.perform(get("/").cookie(new Cookie(IntroController.SEEN, "1"))).andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        assertThat(html).contains("href=\"/tunel\"", "Tabak tünelinde gez");
    }
}
