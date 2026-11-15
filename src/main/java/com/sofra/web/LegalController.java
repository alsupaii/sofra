package com.sofra.web;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

/**
 * Yasal sayfalar (konsey kararı, 2026-11-09): KVKK aydınlatma metni, çerez bilgisi, kullanım koşulları.
 * Metinler Türkçe; İngilizce ekranda başta kısa bir İngilizce not çıkar. İletişim e-postası altbilgiden gelir.
 */
@Controller
public class LegalController {

    @GetMapping("/gizlilik")
    public String privacy() {
        return "gizlilik";
    }

    @GetMapping("/cerezler")
    public String cookies() {
        return "cerezler";
    }

    @GetMapping("/kosullar")
    public String terms() {
        return "kosullar";
    }
}
