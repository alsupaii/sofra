package com.sofra.domain;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class QuantityTest {

    @Test
    void wholeAmountHasNoFraction() {
        assertThat(new Quantity(2, "su bardağı").text()).isEqualTo("2 su bardağı");
    }

    @Test
    void scaledCupsUseKitchenFractions() {
        assertThat(new Quantity(2, "su bardağı").times(8.0 / 6).text()).isEqualTo("2⅔ su bardağı");
        assertThat(new Quantity(1.25, "yemek kaşığı").text()).isEqualTo("1¼ yemek kaşığı");
        assertThat(new Quantity(0.5, "çay kaşığı").text()).isEqualTo("½ çay kaşığı");
    }

    @Test
    void tinyAmountNeverShowsZero() {
        assertThat(new Quantity(1, "çay kaşığı").times(1.0 / 6).text()).isEqualTo("¼ çay kaşığı");
    }

    @Test
    void gramsRoundToFive() {
        assertThat(new Quantity(300, "g").times(8.0 / 6).text()).isEqualTo("400 g");
        assertThat(new Quantity(300, "g").times(7.0 / 6).text()).isEqualTo("350 g");
        assertThat(new Quantity(300, "g").times(5.0 / 6).text()).isEqualTo("250 g");
    }

    @Test
    void piecesRoundToHalf() {
        assertThat(new Quantity(3, "adet").times(5.0 / 4).text()).isEqualTo("4 adet");
        assertThat(new Quantity(2, "adet orta boy").times(7.0 / 6).text()).isEqualTo("2½ adet orta boy");
    }

    @Test
    void sameUnitAdds() {
        assertThat(new Quantity(1, "yemek kaşığı").plus(new Quantity(5, "yemek kaşığı")).text())
                .isEqualTo("6 yemek kaşığı");
    }
}
