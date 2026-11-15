package com.sofra.web;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

/**
 * "Nasıl yapıldı" sayfası: Programlamada Yeni Eğilimler dersinin konularını sitedeki canlı ekranlara bağlar
 * (konsey kararı 10.11: her bölüm canlı bir ekrana bağlanır, bağlanamayan bölüm sayfada yer almaz).
 */
@Controller
public class PyeController {

    @GetMapping("/pye")
    public String pye() {
        return "pye";
    }
}
