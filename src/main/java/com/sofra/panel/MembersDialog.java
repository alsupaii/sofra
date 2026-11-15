package com.sofra.panel;

import java.awt.BorderLayout;
import java.awt.Color;
import java.awt.FlowLayout;
import java.awt.Font;
import java.util.List;
import javax.swing.BorderFactory;
import javax.swing.JButton;
import javax.swing.JDialog;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.JOptionPane;
import javax.swing.JPanel;
import javax.swing.JScrollPane;
import javax.swing.JTable;
import javax.swing.ListSelectionModel;
import javax.swing.SwingWorker;
import javax.swing.table.DefaultTableModel;

/**
 * Sitenin üyeleri: ad, e-posta, kayıt tarihi, sipariş sayısı. Seçili üye siparişleriyle birlikte silinebilir.
 * Şifreler görünmez (veritabanında da yalnız BCrypt özeti var).
 */
final class MembersDialog extends JDialog {

    private final PhoneServer phone;
    private final DefaultTableModel model = new DefaultTableModel(
            new String[] {"No", "Ad", "E-posta", "Kayıt", "Sipariş"}, 0) {
        @Override
        public boolean isCellEditable(int row, int column) {
            return false;
        }
    };
    private final JTable table = new JTable(model);
    private final JLabel info = new JLabel(" ");
    private final JButton refresh;
    private final JButton delete;

    MembersDialog(JFrame owner, PhoneServer phone) {
        super(owner, "Sofra · Üyeler", false);
        this.phone = phone;
        table.setRowHeight(28);
        table.setFont(new Font("Segoe UI", Font.PLAIN, 14));
        table.getTableHeader().setFont(new Font("Segoe UI", Font.BOLD, 13));
        table.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
        table.getColumnModel().getColumn(0).setMaxWidth(50);
        table.getColumnModel().getColumn(2).setPreferredWidth(240);
        table.getColumnModel().getColumn(4).setMaxWidth(70);

        refresh = button("Yenile", SofraPanel.GREEN);
        refresh.addActionListener(e -> load());
        delete = button("Seçili üyeyi sil", new Color(0xB3412E));
        delete.addActionListener(e -> deleteSelected());

        JPanel buttons = new JPanel(new FlowLayout(FlowLayout.RIGHT, 8, 0));
        buttons.setOpaque(false);
        buttons.add(refresh);
        buttons.add(delete);
        JPanel foot = new JPanel(new BorderLayout());
        foot.setOpaque(false);
        foot.add(info, BorderLayout.CENTER);
        foot.add(buttons, BorderLayout.EAST);

        JLabel note = new JLabel("<html>Üyeler telefondaki veritabanında duruyor. Şifreler görünmez. "
                + "Silinen üyenin siparişleri de silinir; geri alınamaz.</html>");
        note.setForeground(new Color(0x5C665E));

        JPanel root = new JPanel(new BorderLayout(0, 10));
        root.setBackground(SofraPanel.CREAM);
        root.setBorder(BorderFactory.createEmptyBorder(14, 16, 14, 16));
        root.add(note, BorderLayout.NORTH);
        root.add(new JScrollPane(table), BorderLayout.CENTER);
        root.add(foot, BorderLayout.SOUTH);
        setContentPane(root);
        setSize(720, 460);
        setLocationRelativeTo(owner);
        load();
    }

    private static JButton button(String text, Color color) {
        JButton b = new JButton(text);
        b.setFont(new Font("Segoe UI", Font.BOLD, 13));
        b.setForeground(Color.WHITE);
        b.setBackground(color);
        b.setOpaque(true);
        b.setBorderPainted(false);
        b.setFocusPainted(false);
        b.setBorder(BorderFactory.createEmptyBorder(8, 14, 8, 14));
        return b;
    }

    private void load() {
        run("uyeler", "Üyeler okunuyor...");
    }

    private void deleteSelected() {
        int row = table.getSelectedRow();
        if (row < 0) {
            info.setText("Önce listeden bir üye seç.");
            return;
        }
        long id = (Long) model.getValueAt(row, 0);
        String who = model.getValueAt(row, 1) + " (" + model.getValueAt(row, 2) + ")";
        int answer = JOptionPane.showConfirmDialog(this, who + "\nBu üye ve siparişleri kalıcı olarak silinecek. Emin misin?",
                "Üyeyi sil", JOptionPane.YES_NO_OPTION, JOptionPane.WARNING_MESSAGE);
        if (answer == JOptionPane.YES_OPTION) {
            run("uye-sil " + id + " ; bash ~/.sofra/kontrol.sh uyeler", "Üye siliniyor...");
        }
    }

    /** Komutu arka planda çalıştırır; bitince tabloyu yeniler. */
    private void run(String action, String message) {
        refresh.setEnabled(false);
        delete.setEnabled(false);
        info.setText(message);
        new SwingWorker<PhoneServer.Status, Void>() {
            @Override
            protected PhoneServer.Status doInBackground() {
                return phone.connected() ? phone.command(action) : null;
            }

            @Override
            protected void done() {
                try {
                    PhoneServer.Status s = get();
                    if (s == null) {
                        info.setText("Telefon bağlı değil.");
                        return;
                    }
                    List<PhoneServer.Member> members = s.members();
                    model.setRowCount(0);
                    members.forEach(m -> model.addRow(new Object[] {m.id(), m.name(), m.email(), m.joined(), m.orders()}));
                    String deleted = s.values().get("silindi");
                    info.setText(!s.errors().isEmpty() ? "Hata: " + String.join(" · ", s.errors())
                            : (deleted != null ? deleted + " numaralı üye silindi. " : "") + members.size() + " üye.");
                } catch (Exception e) {
                    info.setText("Hata: " + e.getMessage());
                } finally {
                    refresh.setEnabled(true);
                    delete.setEnabled(true);
                }
            }
        }.execute();
    }
}
