package com.sofra.masaustu;

import com.sofra.domain.ReceiptSaveException;
import com.sofra.pricing.AbstractPricingStrategy;
import com.sofra.pricing.PricedLine;
import com.sofra.pricing.PricingResult;
import java.io.BufferedWriter;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/** Sepeti düz metin fiş olarak dosyaya yazar. Veritabanına hiçbir şey yazılmaz. */
public final class ReceiptWriter {

    private static final DateTimeFormatter WHEN = DateTimeFormatter.ofPattern("dd.MM.yyyy HH:mm");

    private ReceiptWriter() {
    }

    /** Satırlar birden çok mağazadan geliyorsa "2 market (A + B)"; tek mağazada strateji adı olduğu gibi. */
    static String storeHeader(PricingResult result, AbstractPricingStrategy strategy) {
        if (result instanceof PricingResult.Priced p && p.storeCount() > 1) {
            return p.storeCount() + " market (" + p.storeLabel() + ")";
        }
        return strategy.displayName();
    }

    /** Dosya yazılamazsa (disk dolu, izin yok...) IOException yakalanır, ReceiptSaveException olarak iletilir. */
    public static void write(Path file, ShoppingCart cart, AbstractPricingStrategy strategy) {
        PricingResult result = strategy.price(cart.lines());
        try (BufferedWriter out = Files.newBufferedWriter(file, StandardCharsets.UTF_8)) {
            out.write("SOFRA · ALIŞVERİŞ FİŞİ\n");
            out.write("Tarih: " + LocalDateTime.now().format(WHEN) + "\n");
            out.write("Mağaza: " + storeHeader(result, strategy) + "\n\n");
            out.write("Tarifler:\n");
            for (CartItem item : cart.getItems()) {
                out.write("  - " + item + "\n");
            }
            out.write("\nAlınacaklar:\n");
            switch (result) {
                case PricingResult.Priced p -> {
                    for (PricedLine line : p.lines()) {
                        out.write(String.format("  %-40s %-14s %12s%n", line.offer().product().title(),
                                line.offer().chain().name(), line.lineTotal().format()));
                    }
                    if (!p.missing().isEmpty()) {
                        out.write("\nHiçbir markette fiyatı yok: " + String.join(", ", p.missingNames()) + "\n");
                    }
                    out.write("\nTOPLAM: " + p.total().format() + "\n");
                }
                case PricingResult.NotInStore n -> out.write("  Hiçbir markette fiyatı yok: " + String.join(", ", n.missingNames()) + "\n");
                case PricingResult.NothingToBuy x -> out.write("  Alınacak malzeme yok.\n");
            }
            out.write("\nFiyatlar marketfiyati.org.tr anlık görüntüsünden. Ödeme alınmaz.\n");
        } catch (IOException e) {
            throw new ReceiptSaveException(file, e);
        }
    }
}
