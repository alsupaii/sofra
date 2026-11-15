package com.sofra.domain;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class MoneyTest {

    @Test
    void formatsLiraWithCommaAndSymbol() {
        assertThat(Money.ofKurus(67775).format()).isEqualTo("677,75 ₺");
    }

    @Test
    void padsSingleDigitKurus() {
        assertThat(Money.ofKurus(5).format()).isEqualTo("0,05 ₺");
        assertThat(Money.ofKurus(100).format()).isEqualTo("1,00 ₺");
    }

    @Test
    void groupsThousandsWithDots() {
        assertThat(Money.ofKurus(123456789).format()).isEqualTo("1.234.567,89 ₺");
    }

    @Test
    void ofLiraAvoidsFloatingPointDrift() {
        assertThat(Money.ofLira(82.95).kurus()).isEqualTo(8295);
        assertThat(Money.ofLira(136.9).kurus()).isEqualTo(13690);
    }

    @Test
    void plusAndTimes() {
        assertThat(Money.ofKurus(8295).plus(Money.ofKurus(3495)).kurus()).isEqualTo(11790);
        assertThat(Money.ofKurus(8295).times(3).kurus()).isEqualTo(24885);
    }

    @Test
    void comparesByAmount() {
        assertThat(Money.ofKurus(100)).isLessThan(Money.ofKurus(101));
    }
}
