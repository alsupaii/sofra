package com.sofra.order;

import com.sofra.domain.Lang;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Demo sipariş formu. Ödeme yok (konsey kararı, 2026-11-09): yalnız teslimat saati seçilir.
 * Adres, telefon ve kart bilgisi istenmez ve saklanmaz.
 */
public record OrderForm(String slot) {

    public static OrderForm empty() {
        return new OrderForm("");
    }

    /** Alan adı -> hata metninin anahtarı (messages*.properties). Boşsa form geçerli. */
    public Map<String, String> errors(LocalDateTime now) {
        Map<String, String> e = new LinkedHashMap<>();
        if (slot == null || !slots(now).contains(slot)) {
            e.put("teslimat", "error.slot");
        }
        return e;
    }

    /**
     * Seçilebilir saatler: en az 1 saat sonra başlayan ilk 4 iki saatlik aralık, 10:00 ile 22:00 arası.
     * Örnek: saat 16:30 ise "Bugün 18:00-20:00", "Bugün 20:00-22:00", "Yarın 10:00-12:00", "Yarın 12:00-14:00".
     */
    public static List<String> slots(LocalDateTime now) {
        List<String> out = new ArrayList<>();
        LocalDateTime t = now.plusHours(1).withMinute(0).withSecond(0).withNano(0).plusHours(1);
        while (out.size() < 4) {
            int h = t.getHour();
            if (h >= 10 && h <= 20 && h % 2 == 0) {
                String day = t.toLocalDate().equals(now.toLocalDate()) ? "Bugün" : "Yarın";
                out.add(String.format("%s %02d:00-%02d:00", day, h, h + 2));
            }
            t = t.plusHours(1);
        }
        return out;
    }

    /** Saat Türkçe saklanır ("Bugün 18:00-20:00"); İngilizce ekranda "Today 18:00-20:00" yazar. */
    public static String slotText(String slot, Lang lang) {
        if (lang != Lang.EN || slot == null) {
            return slot;
        }
        return slot.replaceFirst("^Bugün ", "Today ").replaceFirst("^Yarın ", "Tomorrow ");
    }
}
