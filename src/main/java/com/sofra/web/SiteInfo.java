package com.sofra.web;

import java.sql.Timestamp;
import java.time.format.DateTimeFormatter;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.boot.info.BuildProperties;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/** Sürüm ve fiyat tarihi: her sayfanın altbilgisi ve /health için. Hata bildirimlerini kesinleştirir. */
@Component
public class SiteInfo {

    static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("dd.MM.yyyy");

    private final JdbcTemplate jdbc;
    private final String version;

    public SiteInfo(JdbcTemplate jdbc, ObjectProvider<BuildProperties> build) {
        this.jdbc = jdbc;
        BuildProperties props = build.getIfAvailable();
        this.version = props == null ? "dev" : props.getVersion() + " (" + DATE.format(
                props.getTime().atZone(java.time.ZoneId.of("Europe/Istanbul"))) + ")";
    }

    public String version() {
        return version;
    }

    /** En yeni fiyat kaydının tarihi; kayıt yoksa "yok". */
    public String priceDate() {
        Timestamp latest = jdbc.queryForObject("SELECT MAX(index_time) FROM price_snapshot", Timestamp.class);
        return latest == null ? "yok" : DATE.format(latest.toLocalDateTime());
    }

    public int count(String table) {
        if (!table.matches("[a-z_]+")) {
            throw new IllegalArgumentException(table);
        }
        Integer n = jdbc.queryForObject("SELECT COUNT(*) FROM " + table, Integer.class);
        return n == null ? 0 : n;
    }
}
