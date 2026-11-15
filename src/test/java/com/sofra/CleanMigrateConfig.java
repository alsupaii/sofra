package com.sofra;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.flyway.FlywayMigrationStrategy;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

/** Testte veritabanını temizler ve baştan göç eder. Yalnız sofra_test adresine izin verir. */
@Configuration
@Profile("test")
class CleanMigrateConfig {

    @Bean
    FlywayMigrationStrategy cleanThenMigrate(@Value("${spring.datasource.url}") String url) {
        if (!url.contains("/sofra_test")) {
            throw new IllegalStateException("Test yalnız sofra_test veritabanına gider. Adres: " + url);
        }
        return flyway -> {
            flyway.clean();
            flyway.migrate();
        };
    }
}
