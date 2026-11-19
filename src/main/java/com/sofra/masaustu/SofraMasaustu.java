package com.sofra.masaustu;

import com.sofra.domain.StoreChain;
import com.sofra.pricing.AbstractPricingStrategy;
import com.sofra.pricing.CheapestPerItemStrategy;
import com.sofra.pricing.PriceSource;
import com.sofra.pricing.SnapshotPriceSource;
import com.sofra.pricing.StoreWithFallbackStrategy;
import com.sofra.recipe.RecipeRepository;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import javax.swing.SwingUtilities;
import javax.swing.UIManager;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.SingleConnectionDataSource;

/**
 * Sofra'nın masaüstü yüzü (NTP sunumu): market otomasyonu. Web sitesiyle aynı Java sınıflarını kullanır.
 * Spring uygulaması ve web sunucusu açılmaz. Veritabanı bağlantısı salt okunurdur: pencere hiçbir kaydı değiştiremez.
 */
public final class SofraMasaustu {

    private SofraMasaustu() {
    }

    public static void main(String[] args) throws SQLException {
        String url = env("SOFRA_DB_URL", "jdbc:mysql://127.0.0.1:3407/sofra?useUnicode=true"
                + "&characterEncoding=utf8&allowPublicKeyRetrieval=true&useSSL=false");
        SingleConnectionDataSource db = new SingleConnectionDataSource(url, env("SOFRA_DB_USER", "sofra"),
                env("SOFRA_DB_PASSWORD", "sofra-dev"), true);
        db.getConnection().setReadOnly(true);
        JdbcTemplate jdbc = new JdbcTemplate(db);

        RecipeRepository recipes = new RecipeRepository(jdbc, true);
        PriceSource prices = new SnapshotPriceSource(jdbc);
        List<StoreChain> stores = jdbc.query("SELECT id, code, name FROM store_chain ORDER BY id",
                (rs, i) -> new StoreChain(rs.getLong("id"), rs.getString("code"), rs.getString("name")));

        List<AbstractPricingStrategy> strategies = strategies(prices, stores);

        SwingUtilities.invokeLater(() -> {
            try {
                // Platformdan bağımsız görünüm: düğme renkleri (yeşil, turuncu) Windows'ta da korunur.
                UIManager.setLookAndFeel(UIManager.getCrossPlatformLookAndFeelClassName());
            } catch (ReflectiveOperationException | javax.swing.UnsupportedLookAndFeelException e) {
                // Varsayılan görünüm kalır.
            }
            new SofraPencere(recipes.findAll(), strategies).setVisible(true);
        });
    }

    /**
     * Çok biçimlilik: listede iki farklı alt sınıf yan yana durur, pencere hepsine aynı tipten (üst sınıf) bakar.
     * Mağaza seçenekleri web sitesindeki kuralla aynıdır (StoreWithFallbackStrategy): seçili mağazada olmayan malzeme
     * başka mağazadan alınır. Aynı sepet web ve masaüstünde aynı toplamı verir.
     */
    static List<AbstractPricingStrategy> strategies(PriceSource prices, List<StoreChain> stores) {
        List<AbstractPricingStrategy> strategies = new ArrayList<>();
        stores.forEach(s -> strategies.add(new StoreWithFallbackStrategy(prices, s)));
        strategies.add(new CheapestPerItemStrategy(prices));
        return strategies;
    }

    private static String env(String name, String fallback) {
        String value = System.getenv(name);
        return value == null || value.isBlank() ? fallback : value;
    }
}
