package com.sofra.account;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

@Repository
public class UserRepository {

    private static final RowMapper<User> USER = (rs, n) -> new User(rs.getLong("id"), rs.getString("email"),
            rs.getString("display_name"), rs.getInt("default_servings"));

    private final JdbcTemplate jdbc;

    public UserRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** Yeni kullanıcı. E-postayı veritabanındaki tetikleyici küçük harfe çevirir. */
    public long create(String email, String displayName, String passwordHash, int defaultServings) {
        var keys = new GeneratedKeyHolder();
        jdbc.update(con -> {
            PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO users (email, display_name, password_hash, default_servings) VALUES (?, ?, ?, ?)",
                    Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, email);
            ps.setString(2, displayName);
            ps.setString(3, passwordHash);
            ps.setInt(4, defaultServings);
            return ps;
        }, keys);
        return keys.getKey().longValue();
    }

    public boolean emailExists(String email) {
        Integer n = jdbc.queryForObject("SELECT COUNT(*) FROM users WHERE email = LOWER(TRIM(?))", Integer.class, email);
        return n != null && n > 0;
    }

    public Optional<User> findById(long id) {
        return jdbc.query("SELECT * FROM users WHERE id = ?", USER, id).stream().findFirst();
    }

    public Optional<User> findByEmail(String email) {
        return jdbc.query("SELECT * FROM users WHERE email = LOWER(TRIM(?))", USER, email).stream().findFirst();
    }

    /** Giriş kontrolü için şifre özeti; kullanıcı yoksa boş. */
    public Optional<String> passwordHash(String email) {
        return jdbc.queryForList("SELECT password_hash FROM users WHERE email = LOWER(TRIM(?))", String.class, email)
                .stream().findFirst();
    }

    public void updateDefaultServings(long id, int servings) {
        jdbc.update("UPDATE users SET default_servings = ? WHERE id = ?", servings, id);
    }

    /**
     * Hesabı ve hesaba bağlı tüm siparişleri siler (KVKK md.11: silme hakkı). Tek işlem: biri başarısız olursa
     * hiçbiri silinmez. Yabancı anahtarlarda ON DELETE CASCADE yok; sıra çocuktan ebeveyne.
     */
    @Transactional
    public void delete(long id) {
        jdbc.update("DELETE oi FROM order_item oi JOIN orders o ON o.id = oi.order_id WHERE o.user_id = ?", id);
        jdbc.update("DELETE orc FROM order_recipe orc JOIN orders o ON o.id = orc.order_id WHERE o.user_id = ?", id);
        jdbc.update("DELETE FROM orders WHERE user_id = ?", id);
        jdbc.update("DELETE FROM users WHERE id = ?", id);
    }
}
