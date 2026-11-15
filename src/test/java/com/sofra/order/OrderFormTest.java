package com.sofra.order;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDateTime;
import org.junit.jupiter.api.Test;

class OrderFormTest {

    @Test
    void slotsStartAtLeastOneHourLaterAndSkipTheNight() {
        assertThat(OrderForm.slots(LocalDateTime.of(2026, 10, 16, 16, 30)))
                .containsExactly("Bugün 18:00-20:00", "Bugün 20:00-22:00", "Yarın 10:00-12:00", "Yarın 12:00-14:00");
        assertThat(OrderForm.slots(LocalDateTime.of(2026, 10, 16, 23, 10)).get(0)).isEqualTo("Yarın 10:00-12:00");
    }

    @Test
    void onlyAnOfferedSlotIsAccepted() {
        LocalDateTime now = LocalDateTime.of(2026, 10, 16, 16, 30);
        assertThat(new OrderForm("Bugün 18:00-20:00").errors(now)).isEmpty();
        assertThat(new OrderForm("Bugün 03:00-05:00").errors(now)).containsKey("teslimat");
        assertThat(new OrderForm(null).errors(now)).containsKey("teslimat");
    }
}
