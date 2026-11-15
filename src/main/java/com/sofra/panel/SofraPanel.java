package com.sofra.panel;

import java.awt.BasicStroke;
import java.awt.BorderLayout;
import java.awt.Color;
import java.awt.Cursor;
import java.awt.Desktop;
import java.awt.Dimension;
import java.awt.FlowLayout;
import java.awt.Font;
import java.awt.Graphics;
import java.awt.Graphics2D;
import java.awt.GridBagConstraints;
import java.awt.GridBagLayout;
import java.awt.Image;
import java.awt.Insets;
import java.awt.RenderingHints;
import java.awt.Toolkit;
import java.awt.datatransfer.StringSelection;
import java.net.URI;
import java.net.URL;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.function.Supplier;
import javax.swing.BorderFactory;
import javax.swing.ImageIcon;
import javax.swing.JButton;
import javax.swing.JComponent;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.JOptionPane;
import javax.swing.JPanel;
import javax.swing.JScrollPane;
import javax.swing.JTextArea;
import javax.swing.JTextField;
import javax.swing.SwingUtilities;
import javax.swing.SwingWorker;
import javax.swing.Timer;
import javax.swing.UIManager;
import javax.swing.WindowConstants;

/**
 * Sofra Yönetim Paneli. Telefon sunucusunu bilgisayardan yönetir: veritabanı, site ve internet yayını.
 * Telefon USB ile bağlı olmalı. Yayın, Cloudflare'in hesapsız tüneliyle açılır; adres her açılışta değişir.
 */
public final class SofraPanel extends JFrame {

    static final Color GREEN = new Color(0x1F6B43);
    static final Color CREAM = new Color(0xF3F1EA);
    static final Color ORANGE = new Color(0xC8642A);
    static final Color GREY = new Color(0x9AA59B);
    static final Color INK = new Color(0x1D2A20);
    private static final DateTimeFormatter CLOCK = DateTimeFormatter.ofPattern("HH:mm:ss");

    private final PhoneServer phone = new PhoneServer();
    private final StatusRow phoneRow = new StatusRow("Telefon (USB)", "Kablo ve hata ayıklama izni");
    private final StatusRow dbRow = new StatusRow("Veritabanı", "MariaDB, telefonda");
    private final StatusRow siteRow = new StatusRow("Site", "Sofra, telefonda");
    private final StatusRow liveRow = new StatusRow("İnternet yayını", "Cloudflare tüneli");
    private final StatusRow membersRow = new StatusRow("Üyeler", "Sitede hesap açanlar");
    private final JTextField link = new JTextField();
    private final JLabel battery = new JLabel(" ");
    private final JTextArea log = new JTextArea(6, 40);
    private final List<JButton> actions;
    private boolean busy;

    private SofraPanel() {
        super("Sofra Yönetim Paneli");
        JButton dbOn = button("Aç", GREEN, () -> command("db-ac", "Veritabanı açılıyor..."));
        JButton dbOff = button("Kapat", GREY, () -> confirm("Veritabanı kapanınca site ve yayın da kapanır. Devam edilsin mi?")
                && command("db-kapat", "Veritabanı kapanıyor..."));
        JButton siteOn = button("Aç", GREEN, () -> command("site-ac", "Site açılıyor (1 dakika sürebilir)..."));
        JButton siteOff = button("Kapat", GREY, () -> command("site-kapat", "Site kapanıyor..."));
        JButton liveOn = button("Yayına aç", ORANGE, () -> confirm("Site internete açılacak. Adresi bilen herkes görebilir.\n"
                + "Bağlantı Cloudflare (ABD) üzerinden geçer. Devam edilsin mi?") && command("yayin-ac", "Yayın açılıyor..."));
        JButton liveOff = button("Yayını kapat", GREY, () -> command("yayin-kapat", "Yayın kapanıyor..."));
        JButton refresh = button("Yenile", GREEN, () -> command("durum", "Durum okunuyor..."));
        JButton members = button("Üyeleri aç", GREEN, () -> {
            new MembersDialog(this, phone).setVisible(true);
            return true;
        });
        actions = List.of(dbOn, dbOff, siteOn, siteOff, liveOn, liveOff, refresh, members);

        JPanel rows = new JPanel(new GridBagLayout());
        rows.setOpaque(false);
        addRow(rows, 0, phoneRow, refresh, null);
        addRow(rows, 1, dbRow, dbOn, dbOff);
        addRow(rows, 2, siteRow, siteOn, siteOff);
        addRow(rows, 3, liveRow, liveOn, liveOff);
        addRow(rows, 4, membersRow, members, null);

        link.setEditable(false);
        link.setFont(new Font("Segoe UI", Font.BOLD, 15));
        link.setForeground(GREEN);
        link.setBorder(BorderFactory.createCompoundBorder(BorderFactory.createLineBorder(GREEN, 2, true),
                BorderFactory.createEmptyBorder(6, 8, 6, 8)));
        JButton copy = button("Kopyala", GREEN, () -> {
            if (!link.getText().isBlank()) {
                Toolkit.getDefaultToolkit().getSystemClipboard().setContents(new StringSelection(link.getText()), null);
                note("Adres panoya kopyalandı. Arkadaşına gönderebilirsin.");
            }
            return true;
        });
        JButton open = button("Tarayıcıda aç", GREEN, () -> browse(link.getText().isBlank()
                ? "http://127.0.0.1:" + PhoneServer.LOCAL_SITE_PORT : link.getText()));
        JPanel linkPanel = new JPanel(new BorderLayout(8, 4));
        linkPanel.setOpaque(false);
        JLabel linkLabel = new JLabel("Paylaşılacak adres (yayın açıkken):");
        linkLabel.setForeground(INK);
        linkPanel.add(linkLabel, BorderLayout.NORTH);
        linkPanel.add(link, BorderLayout.CENTER);
        JPanel linkButtons = new JPanel(new FlowLayout(FlowLayout.RIGHT, 6, 0));
        linkButtons.setOpaque(false);
        linkButtons.add(copy);
        linkButtons.add(open);
        linkPanel.add(linkButtons, BorderLayout.EAST);
        JLabel hint = new JLabel("Yayın kapalıyken \"Tarayıcıda aç\" siteyi yalnız bu bilgisayarda açar (USB üzerinden).");
        hint.setForeground(GREY);
        linkPanel.add(hint, BorderLayout.SOUTH);

        log.setEditable(false);
        log.setFont(new Font("Consolas", Font.PLAIN, 12));
        log.setBackground(Color.WHITE);
        JScrollPane logScroll = new JScrollPane(log);
        logScroll.setBorder(BorderFactory.createTitledBorder("Günlük"));

        JPanel body = new JPanel(new BorderLayout(0, 14));
        body.setBackground(CREAM);
        body.setBorder(BorderFactory.createEmptyBorder(14, 18, 14, 18));
        body.add(rows, BorderLayout.NORTH);
        body.add(linkPanel, BorderLayout.CENTER);
        body.add(logScroll, BorderLayout.SOUTH);

        JPanel root = new JPanel(new BorderLayout());
        root.add(header(), BorderLayout.NORTH);
        root.add(body, BorderLayout.CENTER);
        setContentPane(root);

        Image icon = loadIcon(64);
        if (icon != null) {
            setIconImage(icon);
        }
        setDefaultCloseOperation(WindowConstants.EXIT_ON_CLOSE);
        setSize(720, 700);
        setMinimumSize(new Dimension(620, 620));
        setLocationRelativeTo(null);

        if (!phone.toolsPresent()) {
            note("Eksik araç: " + phone.missingTools());
        }
        command("durum", "Durum okunuyor...");
        new Timer(20_000, e -> {
            if (!busy) {
                command("durum", null);
            }
        }).start();
    }

    private JComponent header() {
        JPanel head = new JPanel(new BorderLayout(12, 0)) {
            @Override
            protected void paintComponent(Graphics g) {
                super.paintComponent(g);
                Graphics2D g2 = (Graphics2D) g;
                g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
                g2.setColor(CREAM);
                for (int x = -10; x < getWidth() + 30; x += 36) {
                    g2.fillOval(x, getHeight() - 9, 36, 22); // sitedeki dalgalı üst bant
                }
            }
        };
        head.setBackground(GREEN);
        head.setBorder(BorderFactory.createEmptyBorder(14, 18, 20, 18));
        Image logo = loadIcon(48);
        if (logo != null) {
            head.add(new JLabel(new ImageIcon(logo)), BorderLayout.WEST);
        }
        JLabel title = new JLabel("<html><span style='font-size:20pt;font-weight:bold'>Sofra</span>"
                + "<br><span style='font-size:11pt'>Yönetim paneli · telefon sunucusu</span></html>");
        title.setForeground(Color.WHITE);
        head.add(title, BorderLayout.CENTER);
        battery.setForeground(Color.WHITE);
        battery.setFont(new Font("Segoe UI", Font.BOLD, 13));
        head.add(battery, BorderLayout.EAST);
        return head;
    }

    private static void addRow(JPanel panel, int y, StatusRow row, JButton a, JButton b) {
        GridBagConstraints c = new GridBagConstraints();
        c.gridy = y;
        c.insets = new Insets(5, 0, 5, 8);
        c.anchor = GridBagConstraints.WEST;
        c.gridx = 0;
        c.weightx = 1;
        c.fill = GridBagConstraints.HORIZONTAL;
        panel.add(row, c);
        c.weightx = 0;
        c.fill = GridBagConstraints.NONE;
        c.gridx = 1;
        panel.add(a, c);
        c.gridx = 2;
        if (b != null) {
            panel.add(b, c);
        }
    }

    private JButton button(String text, Color color, Supplier<Boolean> action) {
        JButton b = new JButton(text);
        b.setFont(new Font("Segoe UI", Font.BOLD, 13));
        b.setForeground(Color.WHITE);
        b.setBackground(color);
        b.setOpaque(true);
        b.setContentAreaFilled(true);
        b.setBorderPainted(false);
        b.setFocusPainted(false);
        b.setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));
        b.setBorder(BorderFactory.createEmptyBorder(8, 14, 8, 14));
        b.addActionListener(e -> action.get());
        return b;
    }

    private boolean confirm(String question) {
        return JOptionPane.showConfirmDialog(this, question, "Onay", JOptionPane.YES_NO_OPTION,
                JOptionPane.WARNING_MESSAGE) == JOptionPane.YES_OPTION;
    }

    /** Komutu arka planda çalıştırır; pencere donmaz. Bitince durum satırları güncellenir. */
    private boolean command(String action, String message) {
        if (busy) {
            return false;
        }
        busy = true;
        actions.forEach(b -> b.setEnabled(false));
        if (message != null) {
            note(message);
        }
        new SwingWorker<PhoneServer.Status, Void>() {
            private boolean usb;
            private String pil = "?";

            @Override
            protected PhoneServer.Status doInBackground() {
                usb = phone.connected();
                if (!usb) {
                    return null;
                }
                pil = phone.battery();
                return phone.command(action);
            }

            @Override
            protected void done() {
                try {
                    show(usb, get());
                    battery.setText("?".equals(pil) ? " " : "Telefon pili: %" + pil);
                } catch (Exception e) {
                    note("Hata: " + e.getMessage());
                } finally {
                    busy = false;
                    actions.forEach(b -> b.setEnabled(true));
                }
            }
        }.execute();
        return true;
    }

    private void show(boolean usb, PhoneServer.Status s) {
        phoneRow.set(usb ? State.ON : State.OFF, usb ? "Bağlı" : "Bağlı değil: kabloyu tak, telefonda Termux açık olsun");
        if (!usb || s == null) {
            dbRow.set(State.UNKNOWN, "Bilinmiyor");
            siteRow.set(State.UNKNOWN, "Bilinmiyor");
            liveRow.set(State.UNKNOWN, "Bilinmiyor");
            membersRow.set(State.UNKNOWN, "Bilinmiyor");
            return;
        }
        dbRow.set(s.on("db") ? State.ON : State.OFF, s.on("db") ? "Açık" : "Kapalı");
        siteRow.set(s.on("site") ? State.ON : State.OFF, s.on("site") ? "Açık" : "Kapalı");
        boolean live = s.on("yayin");
        liveRow.set(live ? State.LIVE : State.OFF, live ? "Açık: adresi bilen herkes görebilir" : "Kapalı: site yalnız bu bilgisayarda");
        link.setText(live ? s.link() : "");
        String count = s.values().get("uye_sayisi");
        membersRow.set(count == null ? State.UNKNOWN : State.ON, count == null ? "Veritabanı kapalı" : count + " kayıtlı üye");
        s.errors().forEach(e -> note("Hata: " + e));
    }

    private void note(String text) {
        log.append(LocalTime.now().format(CLOCK) + "  " + text + "\n");
        log.setCaretPosition(log.getDocument().getLength());
    }

    private boolean browse(String url) {
        try {
            Desktop.getDesktop().browse(URI.create(url));
        } catch (Exception e) {
            note("Tarayıcı açılamadı: " + e.getMessage());
        }
        return true;
    }

    private static Image loadIcon(int size) {
        URL url = SofraPanel.class.getResource("/static/img/app/sofra-192.png");
        return url == null ? null : new ImageIcon(url).getImage().getScaledInstance(size, size, Image.SCALE_SMOOTH);
    }

    enum State { ON, OFF, LIVE, UNKNOWN }

    /** Bir satır: renkli durum ışığı, ad, açıklama ve durum metni. */
    static final class StatusRow extends JPanel {

        private State state = State.UNKNOWN;
        private final JLabel status = new JLabel("…");

        StatusRow(String name, String detail) {
            super(new BorderLayout(10, 0));
            setOpaque(false);
            JComponent light = new JComponent() {
                @Override
                protected void paintComponent(Graphics g) {
                    Graphics2D g2 = (Graphics2D) g;
                    g2.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
                    g2.setColor(switch (state) {
                        case ON -> new Color(0x2E9E5B);
                        case LIVE -> ORANGE;
                        case OFF -> new Color(0xC9CFC8);
                        case UNKNOWN -> new Color(0xE3E1D8);
                    });
                    g2.fillOval(3, 3, 18, 18);
                    g2.setColor(new Color(0, 0, 0, 40));
                    g2.setStroke(new BasicStroke(1.2f));
                    g2.drawOval(3, 3, 18, 18);
                }
            };
            light.setPreferredSize(new Dimension(24, 24));
            JLabel title = new JLabel("<html><b>" + name + "</b> <span style='color:#5c665e'>· " + detail + "</span></html>");
            title.setFont(new Font("Segoe UI", Font.PLAIN, 14));
            title.setForeground(INK);
            status.setFont(new Font("Segoe UI", Font.PLAIN, 13));
            status.setForeground(new Color(0x5C665E));
            JPanel text = new JPanel(new BorderLayout());
            text.setOpaque(false);
            text.add(title, BorderLayout.NORTH);
            text.add(status, BorderLayout.SOUTH);
            add(light, BorderLayout.WEST);
            add(text, BorderLayout.CENTER);
            setBorder(BorderFactory.createCompoundBorder(BorderFactory.createLineBorder(new Color(0xE3E1D8), 1, true),
                    BorderFactory.createEmptyBorder(8, 10, 8, 10)));
            setOpaque(true);
            setBackground(Color.WHITE);
        }

        void set(State newState, String text) {
            state = newState;
            status.setText(text);
            repaint();
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            try {
                UIManager.setLookAndFeel(UIManager.getCrossPlatformLookAndFeelClassName());
            } catch (ReflectiveOperationException | javax.swing.UnsupportedLookAndFeelException e) {
                // Varsayılan görünüm kalır.
            }
            new SofraPanel().setVisible(true);
        });
    }
}
