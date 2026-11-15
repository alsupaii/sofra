package com.sofra.domain;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class ProductTest {

    @Test
    void prettyPackLowercasesAndShortensGram() {
        assertThat(new Product(1, "x", "400 GR").prettyPack()).isEqualTo("400 g");
        assertThat(new Product(1, "x", "1 KG").prettyPack()).isEqualTo("1 kg");
        assertThat(new Product(1, "x", "700 GR").prettyPack()).isEqualTo("700 g");
        assertThat(new Product(1, "x", "6 ADET").prettyPack()).isEqualTo("6 adet");
    }

    @Test
    void packAmountIsInGramsMillilitresOrPieces() {
        assertThat(new Product(1, "x", "400 GR").packAmount()).isEqualTo(400);
        assertThat(new Product(1, "x", "1 KG").packAmount()).isEqualTo(1000);
        assertThat(new Product(1, "x", "2.5 KG").packAmount()).isEqualTo(2500);
        assertThat(new Product(1, "x", "1 LT").packAmount()).isEqualTo(1000);
        assertThat(new Product(1, "x", "6 ADET").packAmount()).isEqualTo(6);
    }

    @Test
    void unknownPackLabelGivesZero() {
        assertThat(new Product(1, "x", "paket").packAmount()).isZero();
    }
}
