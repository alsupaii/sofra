package com.sofra.kitchen;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.TreeMap;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Mutfağım verisi: favori, pişirdim damgası, haftalık menü, bütçe. Tarifler slug ile anılır. */
@Repository
public class KitchenRepository {

    /** Bir tarifin pişirilme özeti. */
    public record CookedRecipe(String slug, int times) {
    }

    private final JdbcTemplate jdbc;

    public KitchenRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public boolean isFavorite(long userId, long recipeId) {
        return count("SELECT COUNT(*) FROM favorite WHERE user_id = ? AND recipe_id = ?", userId, recipeId) > 0;
    }

    /** Favorideyse çıkarır, değilse ekler. Sonuç: işlemden sonra favori mi? */
    public boolean toggleFavorite(long userId, long recipeId) {
        if (jdbc.update("DELETE FROM favorite WHERE user_id = ? AND recipe_id = ?", userId, recipeId) > 0) {
            return false;
        }
        jdbc.update("INSERT INTO favorite (user_id, recipe_id) VALUES (?, ?)", userId, recipeId);
        return true;
    }

    /** Favori tariflerin slug'ları, en yeni önce. */
    public List<String> favorites(long userId) {
        return jdbc.queryForList("""
                SELECT r.slug FROM favorite f JOIN recipe r ON r.id = f.recipe_id
                WHERE f.user_id = ? ORDER BY f.created_at DESC, r.slug""", String.class, userId);
    }

    public void addCooked(long userId, long recipeId) {
        jdbc.update("INSERT INTO cooked (user_id, recipe_id) VALUES (?, ?)", userId, recipeId);
    }

    public int cookedTimes(long userId, long recipeId) {
        return count("SELECT COUNT(*) FROM cooked WHERE user_id = ? AND recipe_id = ?", userId, recipeId);
    }

    /** Pişirilen tarifler, en son pişirilen önce. */
    public List<CookedRecipe> cooked(long userId) {
        return jdbc.query("""
                SELECT r.slug, COUNT(*) AS times, MAX(c.cooked_at) AS last FROM cooked c JOIN recipe r ON r.id = c.recipe_id
                WHERE c.user_id = ? GROUP BY r.slug ORDER BY last DESC, r.slug""",
                (rs, n) -> new CookedRecipe(rs.getString("slug"), rs.getInt("times")), userId);
    }

    /** Gün (1 = Pazartesi) -> tarif slug'ı. */
    public Map<Integer, String> menu(long userId) {
        Map<Integer, String> days = new TreeMap<>();
        jdbc.query("SELECT m.day, r.slug FROM menu_day m JOIN recipe r ON r.id = m.recipe_id WHERE m.user_id = ?",
                rs -> {
                    days.put(rs.getInt("day"), rs.getString("slug"));
                }, userId);
        return days;
    }

    /** O günün tarifini koyar; günde başka tarif varsa yerini alır. */
    public void setMenuDay(long userId, int day, long recipeId) {
        jdbc.update("""
                INSERT INTO menu_day (user_id, day, recipe_id) VALUES (?, ?, ?)
                ON DUPLICATE KEY UPDATE recipe_id = VALUES(recipe_id)""", userId, day, recipeId);
    }

    public void clearMenuDay(long userId, int day) {
        jdbc.update("DELETE FROM menu_day WHERE user_id = ? AND day = ?", userId, day);
    }

    public Optional<Integer> budget(long userId) {
        return jdbc.queryForList("SELECT lira FROM kitchen_budget WHERE user_id = ?", Integer.class, userId).stream()
                .findFirst();
    }

    /** lira boşsa bütçe kalkar. */
    public void setBudget(long userId, Integer lira) {
        if (lira == null) {
            jdbc.update("DELETE FROM kitchen_budget WHERE user_id = ?", userId);
            return;
        }
        jdbc.update("INSERT INTO kitchen_budget (user_id, lira) VALUES (?, ?) ON DUPLICATE KEY UPDATE lira = VALUES(lira)",
                userId, lira);
    }

    private int count(String sql, Object... args) {
        Integer n = jdbc.queryForObject(sql, Integer.class, args);
        return n == null ? 0 : n;
    }
}
