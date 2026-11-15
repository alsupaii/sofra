package com.sofra.domain;

import java.util.Map;

/**
 * Tarif birimlerinin İngilizcesi. Veritabanında birim Türkçe durur, çünkü yuvarlama kuralı birime bakar ("adet", "g").
 * Örnek: "2 su bardağı" -> "2 cups", "½ çay kaşığı" -> "½ tsp", "2 adet orta boy" -> "2 medium".
 */
final class Units {

    /** Türkçe birim -> {tekil, çoğul}. */
    private static final Map<String, String[]> EN = Map.ofEntries(
            Map.entry("g", new String[] {"g", "g"}),
            Map.entry("ml", new String[] {"ml", "ml"}),
            Map.entry("litre", new String[] {"l", "l"}),
            Map.entry("çay kaşığı", new String[] {"tsp", "tsp"}),
            Map.entry("tatlı kaşığı", new String[] {"dessert spoon", "dessert spoons"}),
            Map.entry("yemek kaşığı", new String[] {"tbsp", "tbsp"}),
            Map.entry("yemek kaşığı tepeleme", new String[] {"heaped tbsp", "heaped tbsp"}),
            Map.entry("yemek kaşığı rendelenmiş", new String[] {"tbsp grated", "tbsp grated"}),
            Map.entry("yemek kaşığı toz", new String[] {"tbsp powder", "tbsp powder"}),
            Map.entry("su bardağı", new String[] {"cup", "cups"}),
            Map.entry("çay bardağı", new String[] {"tea glass", "tea glasses"}),
            Map.entry("kahve fincanı", new String[] {"coffee cup", "coffee cups"}),
            Map.entry("kase", new String[] {"bowl", "bowls"}),
            Map.entry("adet", new String[] {"pc", "pcs"}),
            Map.entry("adet orta boy", new String[] {"medium", "medium"}),
            Map.entry("adet büyük boy", new String[] {"large", "large"}),
            Map.entry("adet büyük", new String[] {"large", "large"}),
            Map.entry("adet küçük boy", new String[] {"small", "small"}),
            Map.entry("adet fileto", new String[] {"fillet", "fillets"}),
            Map.entry("adet kemiksiz", new String[] {"boneless piece", "boneless pieces"}),
            Map.entry("adet cherry", new String[] {"cherry tomato", "cherry tomatoes"}),
            Map.entry("adet kemer", new String[] {"pc", "pcs"}),
            Map.entry("tutam", new String[] {"pinch", "pinches"}),
            Map.entry("diş", new String[] {"clove", "cloves"}),
            Map.entry("dal", new String[] {"sprig", "sprigs"}),
            Map.entry("demet", new String[] {"bunch", "bunches"}),
            Map.entry("dilim", new String[] {"slice", "slices"}),
            Map.entry("damla", new String[] {"drop", "drops"}),
            Map.entry("paket", new String[] {"pack", "packs"}),
            Map.entry("kutu", new String[] {"can", "cans"}),
            Map.entry("küçük kutu", new String[] {"small can", "small cans"}),
            Map.entry("konserve (150 g)", new String[] {"can (150 g)", "cans (150 g)"}),
            Map.entry("limon", new String[] {"lemon", "lemons"}));

    private Units() {
    }

    /** Bilinmeyen birim olduğu gibi kalır; LanguageTest Türkçe harf kalırsa yakalar. */
    static String name(String unit, Lang lang, boolean plural) {
        if (lang == Lang.TR) {
            return unit;
        }
        String[] en = EN.get(unit);
        return en == null ? unit : en[plural ? 1 : 0];
    }
}
