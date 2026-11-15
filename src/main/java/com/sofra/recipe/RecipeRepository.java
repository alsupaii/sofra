package com.sofra.recipe;

import com.sofra.domain.Ingredient;
import com.sofra.domain.Lang;
import com.sofra.domain.Quantity;
import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import com.sofra.domain.RecipeNotFoundException;
import java.util.EnumSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/**
 * Tarifleri okur. Lang.EN ile ad, adımlar ve malzeme adları İngilizce sütunlardan gelir (V14);
 * İngilizce alanı boşsa Türkçesi kullanılır. Kimlik, adres (slug) ve miktarlar iki dilde aynıdır.
 */
@Repository
public class RecipeRepository {

    private final JdbcTemplate jdbc;
    /** true: lisansı kayıtlı olmayan fotoğraf gösterilmez, boş tabak çıkar (konsey kararı, 2026-11-09). */
    private final boolean licensedPhotosOnly;

    public RecipeRepository(JdbcTemplate jdbc,
            @Value("${sofra.photos.licensed-only:true}") boolean licensedPhotosOnly) {
        this.jdbc = jdbc;
        this.licensedPhotosOnly = licensedPhotosOnly;
    }

    public List<Recipe> findAll() {
        return findAll(Lang.TR);
    }

    public List<Recipe> findAll(Lang lang) {
        return jdbc.queryForList("SELECT id FROM recipe ORDER BY id", Long.class).stream().map(id -> load(id, lang))
                .toList();
    }

    /** Tarif adresi -> etiketler. Etiketi olmayan tarif listede yoktur. */
    public Map<String, Set<Goal>> tagsBySlug() {
        Map<String, Set<Goal>> tags = new LinkedHashMap<>();
        jdbc.query("SELECT r.slug, t.tag FROM recipe_tag t JOIN recipe r ON r.id = t.recipe_id ORDER BY r.id, t.tag",
                rs -> {
                    String slug = rs.getString("slug");
                    Goal.fromCode(rs.getString("tag"))
                            .ifPresent(g -> tags.computeIfAbsent(slug, k -> EnumSet.noneOf(Goal.class)).add(g));
                });
        return tags;
    }

    public Optional<Recipe> findBySlug(String slug) {
        return findBySlug(slug, Lang.TR);
    }

    public Optional<Recipe> findBySlug(String slug, Lang lang) {
        return jdbc.queryForList("SELECT id FROM recipe WHERE slug = ?", Long.class, slug).stream().findFirst()
                .map(id -> load(id, lang));
    }

    /** Tarif kesin olmalıysa: yoksa {@link RecipeNotFoundException} fırlatır. Masaüstü penceresi bunu kullanır. */
    public Recipe getBySlug(String slug) {
        return findBySlug(slug).orElseThrow(() -> new RecipeNotFoundException(slug));
    }

    private Recipe load(long id, Lang lang) {
        String name = lang == Lang.EN ? "COALESCE(NULLIF(i.name_en, ''), i.name)" : "i.name";
        String title = lang == Lang.EN ? "COALESCE(NULLIF(title_en, ''), title)" : "title";
        String method = lang == Lang.EN ? "COALESCE(NULLIF(method_text_en, ''), method_text)" : "method_text";
        List<RecipeLine> lines = jdbc.query("SELECT i.id, " + name + " AS name, i.is_staple, ri.amount, ri.unit, "
                + "ri.used_amount FROM recipe_ingredient ri JOIN ingredient i ON i.id = ri.ingredient_id "
                + "WHERE ri.recipe_id = ? ORDER BY ri.sort_order",
                (rs, n) -> new RecipeLine(
                        new Ingredient(rs.getLong("id"), rs.getString("name"), rs.getBoolean("is_staple")),
                        List.of(new Quantity(rs.getDouble("amount"), rs.getString("unit"))), rs.getDouble("used_amount")),
                id);
        return jdbc.queryForObject("SELECT *, " + title + " AS title_x, " + method + " AS method_x FROM recipe WHERE id = ?",
                (rs, n) -> {
                    String license = rs.getString("photo_license");
                    boolean show = !licensedPhotosOnly || (license != null && !license.isBlank());
                    return new Recipe(
                            rs.getLong("id"), rs.getString("slug"), rs.getString("title_x"), rs.getInt("cook_minutes"),
                            rs.getInt("servings"), steps(rs.getString("method_x")),
                            rs.getString("source_name"), rs.getString("source_url"),
                            show ? rs.getString("photo_file") : null, show ? rs.getString("photo_author") : null,
                            show ? license : null, show ? rs.getString("photo_source_url") : null,
                            lines);
                },
                id);
    }

    /** Adımlar satır satır. Windows satır sonundan kalan görünmez karakter ve boş satır atılır. */
    private static List<String> steps(String text) {
        return text.lines().map(String::strip).filter(s -> !s.isEmpty()).toList();
    }
}
