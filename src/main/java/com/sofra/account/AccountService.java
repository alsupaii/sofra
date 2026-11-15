package com.sofra.account;

import com.sofra.domain.Recipe;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Optional;
import java.util.regex.Pattern;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

/** Kayıt ve giriş. Şifre BCrypt ile özetlenir; veritabanında şifrenin kendisi yoktur. */
@Service
public class AccountService {

    public static final int MIN_PASSWORD = 8;
    private static final Pattern EMAIL = Pattern.compile("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$");
    /** Kullanıcı yoksa da aynı süre harcansın diye sahte özet: e-postanın kayıtlı olup olmadığı süreden anlaşılmaz. */
    private static final String DUMMY_HASH = new BCryptPasswordEncoder().encode("sofra-yok-kullanici");

    private final UserRepository users;
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

    public AccountService(UserRepository users) {
        this.users = users;
    }

    /** Kayıt sonucu: başarılıysa user dolu, değilse alan adı -> hata metni. */
    public record Registration(User user, Map<String, String> errors) {
    }

    public Registration register(String name, String email, String password, int servings) {
        Map<String, String> errors = new LinkedHashMap<>();
        String cleanName = name == null ? "" : name.trim();
        String cleanEmail = email == null ? "" : email.trim();
        if (cleanName.isEmpty() || cleanName.length() > 60) {
            errors.put("ad", "error.name");
        }
        if (!EMAIL.matcher(cleanEmail).matches() || cleanEmail.length() > 190) {
            errors.put("eposta", "error.email.invalid");
        } else if (users.emailExists(cleanEmail)) {
            errors.put("eposta", "error.email.taken");
        }
        if (password == null || password.length() < MIN_PASSWORD) {
            errors.put("sifre", "error.password.short");
        } else if (tooLong(password)) {
            errors.put("sifre", "error.password.long");
        }
        if (!errors.isEmpty()) {
            return new Registration(null, errors);
        }
        long id = users.create(cleanEmail, cleanName, encoder.encode(password), Recipe.clampServings(servings));
        return new Registration(users.findById(id).orElseThrow(), Map.of());
    }

    /** BCrypt şifrenin yalnız ilk 72 baytını kullanır; daha uzun şifre reddedilir. */
    private static boolean tooLong(String password) {
        return password.getBytes(StandardCharsets.UTF_8).length > 72;
    }

    /** E-posta ve şifre doğruysa kullanıcı. Yanlışsa boş; hangisinin yanlış olduğu söylenmez. */
    public Optional<User> login(String email, String password) {
        if (email == null || password == null || tooLong(password)) {
            return Optional.empty();
        }
        Optional<String> hash = users.passwordHash(email);
        boolean ok = encoder.matches(password, hash.orElse(DUMMY_HASH)) && hash.isPresent();
        return ok ? users.findByEmail(email) : Optional.empty();
    }
}
