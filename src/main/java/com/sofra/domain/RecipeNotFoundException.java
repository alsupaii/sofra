package com.sofra.domain;

/** İstenen tarif veritabanında yok. Örnek: adres çubuğuna yanlış tarif adı yazıldı. */
public class RecipeNotFoundException extends SofraException {

    private final String slug;

    public RecipeNotFoundException(String slug) {
        super("Tarif bulunamadı: " + slug);
        this.slug = slug;
    }

    public String getSlug() {
        return slug;
    }
}
