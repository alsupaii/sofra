package com.sofra.domain;

import java.util.List;

public record Recipe(
        long id,
        String slug,
        String title,
        int cookMinutes,
        int servings,
        List<String> steps,
        String sourceName,
        String sourceUrl,
        String photoFile,
        String photoAuthor,
        String photoLicense,
        String photoSourceUrl,
        List<RecipeLine> lines) {

    public static final int MIN_SERVINGS = 1;
    public static final int MAX_SERVINGS = 12;

    /** Fotoğrafı henüz gelmeyen tarifte gösterilen boş tabak. */
    public static final String NO_PHOTO = "/img/recipes/bekliyor.svg";

 /** Fotoğraf ürün sahibinden gelmediyse dosya adı boştur (V12). */
    public boolean hasPhoto() {
        return photoFile != null && !photoFile.isBlank();
    }

    /** Görsel, Sofra'nın kendi çizimi mi (V18)? Çizimin kaynak bağlantısı yoktur. */
    public boolean isDrawing() {
        return hasPhoto() && photoFile.endsWith("-cizim.jpg");
    }

    public String photoPath() {
        return hasPhoto() ? "/img/recipes/" + photoFile : NO_PHOTO;
    }

    /**
     * Lisans metninin resmî adresi. CC BY ve CC BY-SA atıfta lisans bağlantısı ister.
     * "CC BY-SA 4.0" -> https://creativecommons.org/licenses/by-sa/4.0/ ; "CC0" -> kamu malı adresi; tanınmazsa null.
     */
    public String photoLicenseUrl() {
        if (photoLicense == null) {
            return null;
        }
        String l = photoLicense.trim();
        if (l.equalsIgnoreCase("CC0") || l.equalsIgnoreCase("CC0 1.0")) {
            return "https://creativecommons.org/publicdomain/zero/1.0/";
        }
        if (l.equalsIgnoreCase("Public domain")) {
            return "https://creativecommons.org/publicdomain/mark/1.0/";
        }
        var m = java.util.regex.Pattern.compile("(?i)^CC (BY(?:-NC)?(?:-SA)?) (\\d\\.\\d)$").matcher(l);
        return m.matches() ? "https://creativecommons.org/licenses/" + m.group(1).toLowerCase() + "/" + m.group(2) + "/"
                : null;
    }

    public static int clampServings(int servings) {
        return Math.max(MIN_SERVINGS, Math.min(MAX_SERVINGS, servings));
    }

    /** Aynı tarif, başka kişi sayısı için. Tüm miktarlar aynı oranda ölçeklenir. */
    public Recipe scaledTo(int newServings) {
        if (newServings == servings) {
            return this;
        }
        double factor = (double) newServings / servings;
        return new Recipe(id, slug, title, cookMinutes, newServings, steps, sourceName, sourceUrl, photoFile, photoAuthor,
                photoLicense, photoSourceUrl, lines.stream().map(l -> l.scaled(factor)).toList());
    }
}
