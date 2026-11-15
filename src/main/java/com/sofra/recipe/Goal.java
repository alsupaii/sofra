package com.sofra.recipe;

import com.sofra.domain.Lang;
import java.util.Arrays;
import java.util.Optional;

/**
 * Tarif etiketi. Tanıtımdaki "Ne olsun?" sorusu ve Tarifler sayfasındaki süzgeç bunu kullanır (recipe_tag).
 * Sıra Samet'in 17.10 isteğindeki sıradır; süzgeç düğmeleri bu sırayla dizilir (V12).
 */
public enum Goal {
    ETLI("etli", "Etli", "Meat"),
    TAVUKLU("tavuklu", "Tavuklu", "Chicken"),
    BALIK("balik", "Balık", "Fish"),
    SPORCU("sporcu", "Sporcu", "Fitness"),
    TATLI("tatli", "Tatlı", "Dessert"),
    SAGLIKLI("saglikli", "Sağlıklı", "Healthy"),
    VEGAN("vegan", "Vegan", "Vegan");

    private final String code;
    private final String label;
    private final String labelEn;

    Goal(String code, String label, String labelEn) {
        this.code = code;
        this.label = label;
        this.labelEn = labelEn;
    }

    public String code() {
        return code;
    }

    public String label() {
        return label;
    }

    public String label(Lang lang) {
        return lang == Lang.EN ? labelEn : label;
    }

    public static Optional<Goal> fromCode(String code) {
        return Arrays.stream(values()).filter(g -> g.code.equals(code)).findFirst();
    }
}
