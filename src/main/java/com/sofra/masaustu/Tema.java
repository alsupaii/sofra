package com.sofra.masaustu;

import java.awt.Color;
import java.awt.Cursor;
import java.awt.Font;
import java.awt.Graphics;
import java.awt.Graphics2D;
import java.awt.Image;
import java.awt.RenderingHints;
import java.awt.geom.Ellipse2D;
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.io.InputStream;
import java.util.HashMap;
import java.util.Map;
import javax.imageio.ImageIO;
import javax.swing.BorderFactory;
import javax.swing.ImageIcon;
import javax.swing.JButton;
import javax.swing.JPanel;

/** Sofra'nın renkleri, yazı tipleri ve yemek çizimleri. Web sitesiyle aynı görünüm: yeşil, krem, turuncu. */
final class Tema {

    static final Color GREEN = new Color(0x1F6B43);
    static final Color GREEN_DARK = new Color(0x17533A);
    static final Color CREAM = new Color(0xF3F1EA);
    static final Color ORANGE = new Color(0xE9A23B);
    static final Color TAG = new Color(0xE8D3A6);
    static final Color INK = new Color(0x1D2A20);
    static final Color MUTED = new Color(0x5C665E);
    static final Color LINE = new Color(0xE3E1D8);

    static final Font TITLE = new Font("Segoe UI", Font.BOLD, 24);
    static final Font BODY = new Font("Segoe UI", Font.PLAIN, 14);
    static final Font BOLD = new Font("Segoe UI", Font.BOLD, 14);
    static final Font PRICE = new Font("Segoe UI", Font.BOLD, 20);

    private static final Map<String, BufferedImage> DRAWINGS = new HashMap<>();

    private Tema() {
    }

    /** Yemeğin çizimi (jar içindeki static/img/recipes/<slug>-cizim.jpg). Yoksa null. */
    static BufferedImage drawing(String slug) {
        return DRAWINGS.computeIfAbsent(slug, s -> {
            try (InputStream in = Tema.class.getResourceAsStream("/static/img/recipes/" + s + "-cizim.jpg")) {
                return in == null ? null : ImageIO.read(in);
            } catch (IOException e) {
                return null;
            }
        });
    }

    /** Çizimi daireye kırpılmış, istenen boyda simge olarak verir (sitedeki tabak gibi). */
    static ImageIcon plate(String slug, int size) {
        BufferedImage src = drawing(slug);
        BufferedImage out = new BufferedImage(size, size, BufferedImage.TYPE_INT_ARGB);
        Graphics2D g = out.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);
        g.setColor(new Color(0, 0, 0, 30));
        g.fill(new Ellipse2D.Double(2, 4, size - 4, size - 4));
        g.setClip(new Ellipse2D.Double(0, 0, size - 4, size - 4));
        if (src != null) {
            g.drawImage(src.getScaledInstance(size - 4, size - 4, Image.SCALE_SMOOTH), 0, 0, null);
        } else {
            g.setColor(LINE);
            g.fillRect(0, 0, size, size);
        }
        g.dispose();
        return new ImageIcon(out);
    }

    static JButton button(String text, Color bg, Color fg) {
        JButton b = new JButton(text);
        b.setFont(BOLD);
        b.setBackground(bg);
        b.setForeground(fg);
        b.setOpaque(true);
        b.setBorderPainted(false);
        b.setFocusPainted(false);
        b.setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));
        b.setBorder(BorderFactory.createEmptyBorder(9, 16, 9, 16));
        return b;
    }

    /** Beyaz, ince çerçeveli kart. */
    static JPanel card(JPanel p) {
        p.setBackground(Color.WHITE);
        p.setBorder(BorderFactory.createCompoundBorder(BorderFactory.createLineBorder(LINE, 1, true),
                BorderFactory.createEmptyBorder(12, 14, 12, 14)));
        return p;
    }

    /** Sitedeki dalgalı yeşil üst bant. */
    static JPanel header() {
        JPanel head = new JPanel(new java.awt.BorderLayout(14, 0)) {
            @Override
            protected void paintComponent(Graphics g) {
                super.paintComponent(g);
                Graphics2D g2 = (Graphics2D) g;
                g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
                g2.setColor(CREAM);
                for (int x = -10; x < getWidth() + 30; x += 36) {
                    g2.fillOval(x, getHeight() - 9, 36, 22);
                }
            }
        };
        head.setBackground(GREEN);
        head.setBorder(BorderFactory.createEmptyBorder(12, 18, 20, 18));
        return head;
    }
}
