package com.sofra.domain;

/** Para tutarı, kuruş cinsinden tam sayı. Ondalık sayı hatası olmaz. */
public record Money(long kurus) implements Comparable<Money> {

    public static final Money ZERO = new Money(0);

    public static Money ofKurus(long kurus) {
        return new Money(kurus);
    }

    public static Money ofLira(double lira) {
        return new Money(Math.round(lira * 100));
    }

    public Money plus(Money other) {
        return new Money(kurus + other.kurus);
    }

    public Money minus(Money other) {
        return new Money(kurus - other.kurus);
    }

    public Money times(int count) {
        return new Money(kurus * count);
    }

    @Override
    public int compareTo(Money other) {
        return Long.compare(kurus, other.kurus);
    }

    /** Türkçe gösterim: binlik nokta, ondalık virgül, sonda ₺. */
    public String format() {
        return format(Lang.TR);
    }

    /** İngilizce gösterim: başta ₺, binlik virgül, ondalık nokta. Örnek: "₺1,234.56". */
    public String format(Lang lang) {
        long abs = Math.abs(kurus);
        long lira = abs / 100;
        long frac = abs % 100;
        String cents = (frac < 10 ? "0" : "") + frac;
        String sign = kurus < 0 ? "-" : "";
        if (lang == Lang.EN) {
            return sign + "₺" + groupThousands(lira, ',') + "." + cents;
        }
        return sign + groupThousands(lira, '.') + "," + cents + " ₺";
    }

    private static String groupThousands(long number, char separator) {
        String digits = Long.toString(number);
        StringBuilder out = new StringBuilder();
        int count = 0;
        for (int i = digits.length() - 1; i >= 0; i--) {
            out.append(digits.charAt(i));
            if (++count % 3 == 0 && i > 0) {
                out.append(separator);
            }
        }
        return out.reverse().toString();
    }
}
