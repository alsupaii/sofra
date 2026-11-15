package com.sofra.order;

import java.time.Clock;
import java.time.ZoneId;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/** Teslimat saatleri ve kart son kullanma tarihi İstanbul saatiyle hesaplanır. Testte sabit saat verilebilir. */
@Configuration
class ClockConfig {

    @Bean
    Clock clock() {
        return Clock.system(ZoneId.of("Europe/Istanbul"));
    }
}
