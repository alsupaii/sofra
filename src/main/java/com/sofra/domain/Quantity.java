package com.sofra.domain;

/**
 * Tarifte yazan miktar: sayı + birim ("2 su bardağı"). Kişi sayısı değişince sayı ölçeklenir.
 * Gösterim mutfak diliyle yuvarlanır: kaşık ve bardakta ¼ ⅓ ½ ⅔ ¾, adette yarım, gram ve mililitrede 5.
 */
public record Quantity(double amount, String unit) {

    private static final double[] FRACTIONS = {0, 0.25, 1.0 / 3, 0.5, 2.0 / 3, 0.75, 1};
    private static final String[] GLYPHS = {"", "¼", "⅓", "½", "⅔", "¾", ""};

    public Quantity times(double factor) {
        return new Quantity(amount * factor, unit);
    }

    public Quantity plus(Quantity other) {
        return new Quantity(amount + other.amount, unit);
    }

    public String text() {
        return text(Lang.TR);
    }

    /** İngilizcede birim çevrilir ve 1'den büyük sayıda çoğul olur: "2 cups", "½ cup". */
    public String text(Lang lang) {
        String n = number();
        boolean plural = !n.equals("1") && n.chars().anyMatch(Character::isDigit);
        return n + " " + Units.name(unit, lang, plural);
    }

    private String number() {
        if (unit.equals("g") || unit.equals("ml")) {
            return String.valueOf(Math.max(5, Math.round(amount / 5) * 5));
        }
        if (unit.startsWith("adet")) {
            double halves = Math.max(1, Math.round(amount * 2));
            return halves % 2 == 0 ? String.valueOf((long) (halves / 2)) : whole((long) (halves / 2)) + "½";
        }
        if (unit.equals("damla")) {
            return String.valueOf(Math.max(1, Math.round(amount)));
        }
        long whole = (long) Math.floor(amount);
        double rest = amount - whole;
        int best = 0;
        for (int i = 1; i < FRACTIONS.length; i++) {
            if (Math.abs(rest - FRACTIONS[i]) < Math.abs(rest - FRACTIONS[best])) {
                best = i;
            }
        }
        if (best == FRACTIONS.length - 1) {
            whole++;
            best = 0;
        }
        if (whole == 0 && best == 0) {
            return "¼"; // sıfır yazmak yerine en küçük ölçü
        }
        return whole(whole) + GLYPHS[best];
    }

    private static String whole(long n) {
        return n == 0 ? "" : String.valueOf(n);
    }
}
