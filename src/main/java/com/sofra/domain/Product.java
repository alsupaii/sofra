package com.sofra.domain;

import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** @param soldByWeight tartıyla satılan ürün (dökme sebze): fiyat kilo fiyatıdır, paket değil. */
public record Product(long id, String title, String packLabel, boolean soldByWeight) {

    private static final Pattern PACK = Pattern.compile("([\\d.,]+)\\s*(KG|GR|G|LT|L|ML|ADET)\\b");
    private static final Pattern TRAILING_PACK = Pattern.compile("\\s+[\\d.,]+\\s*(kg|gr|g)\\s*$", Pattern.CASE_INSENSITIVE);

    public Product(long id, String title, String packLabel) {
        this(id, title, packLabel, false);
    }

    /** Tartılan üründe başlıktaki "1 Kg" yanıltır: "Kuru Soğan Dökme 1 Kg" -> "Kuru Soğan Dökme". */
    public String displayTitle() {
        return soldByWeight ? TRAILING_PACK.matcher(title).replaceFirst("") : title;
    }

    /** "400 GR" -> "400 g", "1 KG" -> "1 kg". */
    public String prettyPack() {
        return packLabel.toLowerCase(Locale.ROOT).replace("gr", "g");
    }

    /** Paket miktarı: gram, mililitre ya da adet. "1 KG" -> 1000. Etiket tanınmazsa 0. */
    public double packAmount() {
        Matcher m = PACK.matcher(packLabel.toUpperCase(Locale.ROOT));
        if (!m.find()) {
            return 0;
        }
        double value = Double.parseDouble(m.group(1).replace(',', '.'));
        return switch (m.group(2)) {
            case "KG", "LT", "L" -> value * 1000;
            default -> value;
        };
    }
}
