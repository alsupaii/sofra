package com.sofra.masaustu;

import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import com.sofra.domain.SofraException;
import com.sofra.pricing.AbstractPricingStrategy;
import com.sofra.pricing.PricedLine;
import com.sofra.pricing.PricingConfig;
import com.sofra.pricing.PricingResult;
import java.awt.BorderLayout;
import java.awt.Color;
import java.awt.Component;
import java.awt.Dimension;
import java.awt.FlowLayout;
import java.awt.GridLayout;
import java.io.File;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import javax.swing.BorderFactory;
import javax.swing.DefaultListCellRenderer;
import javax.swing.DefaultListModel;
import javax.swing.ImageIcon;
import javax.swing.JButton;
import javax.swing.JComboBox;
import javax.swing.JFileChooser;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.JList;
import javax.swing.JOptionPane;
import javax.swing.JPanel;
import javax.swing.JScrollPane;
import javax.swing.JSpinner;
import javax.swing.JSplitPane;
import javax.swing.JTable;
import javax.swing.JTextField;
import javax.swing.ListSelectionModel;
import javax.swing.SpinnerNumberModel;
import javax.swing.WindowConstants;
import javax.swing.event.DocumentEvent;
import javax.swing.event.DocumentListener;
import javax.swing.table.DefaultTableCellRenderer;

/**
 * Sofra market otomasyonu. Akış: yemeği seç, kişi sayısını ayarla, istemediğin malzemenin işaretini kaldır.
 * Gramajlar, paketler ve fiyat anında yeniden hesaplanır. "Sepete ekle" ile birden çok yemek tek sepette birleşir.
 * Hesabı web sitesiyle aynı sınıflar yapar: AbstractPricingStrategy ve alt sınıfları. Görünüm sitenin renkleri ve çizimleriyle.
 */
final class SofraPencere extends JFrame {

    private static final Locale TR = Locale.forLanguageTag("tr");

    private final List<Recipe> allRecipes;
    private final DefaultListModel<Recipe> recipeModel = new DefaultListModel<>();
    private final JList<Recipe> recipeList = new JList<>(recipeModel);
    private final JTextField search = new JTextField();
    private final JComboBox<AbstractPricingStrategy> strategyBox;
    private final JSpinner servings = new JSpinner(new SpinnerNumberModel(4, Recipe.MIN_SERVINGS, Recipe.MAX_SERVINGS, 1));
    private final Set<Long> excluded = new HashSet<>();
    private final Set<Long> bought = new HashSet<>();
    private final IngredientTableModel table = new IngredientTableModel(this::toggle);
    private final JLabel bigPlate = new JLabel();
    private final JLabel title = new JLabel(" ");
    private final JLabel meta = new JLabel(" ");
    private final JLabel recipeTotal = new JLabel(" ");
    private final JLabel recipeNote = new JLabel(" ");
    private final Map<String, ImageIcon> thumbs = new HashMap<>();

    private final ShoppingCart cart = new ShoppingCart();
    private final DefaultListModel<CartItem> cartModel = new DefaultListModel<>();
    private final JList<CartItem> cartList = new JList<>(cartModel);
    private final JLabel cartTotal = new JLabel("Sepet boş.");

    SofraPencere(List<Recipe> recipes, List<AbstractPricingStrategy> strategies) {
        super("Sofra · Market Otomasyonu (Java Swing)");
        this.allRecipes = List.copyOf(recipes);
        strategyBox = new JComboBox<>(strategies.toArray(AbstractPricingStrategy[]::new));
        strategies.stream().filter(s -> s.store().code().equals(PricingConfig.DEFAULT_STORE_CODE)).findFirst()
                .ifPresent(strategyBox::setSelectedItem);

        JSplitPane split = new JSplitPane(JSplitPane.HORIZONTAL_SPLIT, leftPanel(), rightPanel());
        split.setDividerLocation(270);
        split.setBorder(null);
        split.setDividerSize(6);
        JPanel root = new JPanel(new BorderLayout());
        root.setBackground(Tema.CREAM);
        root.add(header(), BorderLayout.NORTH);
        root.add(split, BorderLayout.CENTER);
        setContentPane(root);

        recipeList.addListSelectionListener(e -> {
            if (!e.getValueIsAdjusting()) {
                excluded.clear();
                bought.clear();
                refresh();
            }
        });
        servings.addChangeListener(e -> refresh());
        strategyBox.addActionListener(e -> {
            refresh();
            refreshCart();
        });
        filter("");

        setIconImage(Tema.plate("menemen", 64).getImage());
        setDefaultCloseOperation(WindowConstants.EXIT_ON_CLOSE);
        setSize(1240, 800);
        setLocationRelativeTo(null);
    }

    private JPanel header() {
        JPanel head = Tema.header();
        JLabel logo = new JLabel("<html><span style='font-size:22pt;font-weight:bold'>Sofra</span>"
                + "<br><span style='font-size:11pt'>Market otomasyonu · tarif seç, istemediğini çıkar, sepeti gör</span></html>");
        logo.setForeground(Color.WHITE);
        head.add(logo, BorderLayout.CENTER);
        JLabel java = new JLabel("Java Swing · web sitesiyle aynı sınıflar");
        java.setForeground(new Color(0xCFE3D6));
        java.setFont(Tema.BODY);
        head.add(java, BorderLayout.EAST);
        return head;
    }

    private JPanel leftPanel() {
        recipeList.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
        recipeList.setFixedCellHeight(58);
        recipeList.setBackground(Tema.CREAM);
        recipeList.setCellRenderer(new DefaultListCellRenderer() {
            @Override
            public Component getListCellRendererComponent(JList<?> list, Object value, int index, boolean selected,
                    boolean focus) {
                Recipe r = (Recipe) value;
                JLabel l = (JLabel) super.getListCellRendererComponent(list, r.title(), index, selected, focus);
                l.setIcon(thumbs.computeIfAbsent(r.slug(), s -> Tema.plate(s, 46)));
                l.setIconTextGap(12);
                l.setFont(selected ? Tema.BOLD : Tema.BODY);
                l.setBorder(BorderFactory.createEmptyBorder(4, 10, 4, 8));
                l.setBackground(selected ? Tema.GREEN : Tema.CREAM);
                l.setForeground(selected ? Color.WHITE : Tema.INK);
                return l;
            }
        });
        search.getDocument().addDocumentListener(new DocumentListener() {
            @Override
            public void insertUpdate(DocumentEvent e) {
                filter(search.getText());
            }

            @Override
            public void removeUpdate(DocumentEvent e) {
                filter(search.getText());
            }

            @Override
            public void changedUpdate(DocumentEvent e) {
                filter(search.getText());
            }
        });
        search.setFont(Tema.BODY);
        search.setBorder(BorderFactory.createCompoundBorder(BorderFactory.createLineBorder(Tema.LINE, 1, true),
                BorderFactory.createEmptyBorder(7, 10, 7, 10)));
        JLabel searchLabel = new JLabel("Yemek ara");
        searchLabel.setFont(Tema.BOLD);
        searchLabel.setForeground(Tema.GREEN);
        JPanel top = new JPanel(new BorderLayout(0, 4));
        top.setOpaque(false);
        top.add(searchLabel, BorderLayout.NORTH);
        top.add(search, BorderLayout.CENTER);

        JScrollPane scroll = new JScrollPane(recipeList);
        scroll.setBorder(BorderFactory.createLineBorder(Tema.LINE));
        JPanel left = new JPanel(new BorderLayout(0, 8));
        left.setBackground(Tema.CREAM);
        left.setBorder(BorderFactory.createEmptyBorder(10, 12, 12, 6));
        left.add(top, BorderLayout.NORTH);
        left.add(scroll, BorderLayout.CENTER);
        return left;
    }

    private JPanel rightPanel() {
        title.setFont(Tema.TITLE);
        title.setForeground(Tema.INK);
        meta.setFont(Tema.BODY);
        meta.setForeground(Tema.MUTED);
        recipeTotal.setFont(Tema.PRICE);
        recipeTotal.setForeground(Tema.GREEN_DARK);
        recipeNote.setForeground(Tema.MUTED);
        cartTotal.setFont(Tema.PRICE);
        cartTotal.setForeground(Tema.GREEN_DARK);
        servings.setFont(Tema.BOLD);
        strategyBox.setFont(Tema.BODY);

        JPanel controls = new JPanel(new FlowLayout(FlowLayout.LEFT, 10, 0));
        controls.setOpaque(false);
        controls.add(label("Kişi sayısı"));
        controls.add(servings);
        controls.add(label("   Mağaza"));
        controls.add(strategyBox);
        JPanel titles = new JPanel(new GridLayout(4, 1, 0, 2));
        titles.setOpaque(false);
        titles.add(title);
        titles.add(meta);
        titles.add(controls);
        JLabel hint = new JLabel("İstemediğinin \"Al\" işaretini kaldır. Evde olmayan temel malzemeyi (yağ, tuz) işaretle. Fiyat yeniden hesaplanır.");
        hint.setForeground(Tema.MUTED);
        titles.add(hint);
        JPanel head = new JPanel(new BorderLayout(18, 0));
        head.setOpaque(false);
        head.add(bigPlate, BorderLayout.WEST);
        head.add(titles, BorderLayout.CENTER);

        JTable grid = new JTable(table);
        grid.setRowHeight(30);
        grid.setFont(Tema.BODY);
        grid.setShowVerticalLines(false);
        grid.setGridColor(Tema.LINE);
        grid.setSelectionBackground(new Color(0xE4EFE7));
        grid.setSelectionForeground(Tema.INK);
        grid.getTableHeader().setFont(Tema.BOLD);
        grid.getTableHeader().setBackground(Tema.CREAM);
        grid.getTableHeader().setForeground(Tema.GREEN);
        grid.getColumnModel().getColumn(0).setMaxWidth(44);
        grid.getColumnModel().getColumn(1).setPreferredWidth(130);
        grid.getColumnModel().getColumn(3).setPreferredWidth(340);
        DefaultTableCellRenderer money = new DefaultTableCellRenderer();
        money.setHorizontalAlignment(JLabel.RIGHT);
        money.setFont(Tema.BOLD);
        grid.getColumnModel().getColumn(5).setCellRenderer(money);
        JScrollPane gridScroll = new JScrollPane(grid);
        gridScroll.setBorder(BorderFactory.createLineBorder(Tema.LINE));
        gridScroll.getViewport().setBackground(Color.WHITE);

        JButton add = Tema.button("Sepete ekle", Tema.ORANGE, Tema.INK);
        add.addActionListener(e -> addToCart());
        JPanel totals = new JPanel(new GridLayout(2, 1));
        totals.setOpaque(false);
        totals.add(recipeTotal);
        totals.add(recipeNote);
        JPanel recipeFoot = new JPanel(new BorderLayout());
        recipeFoot.setOpaque(false);
        recipeFoot.add(totals, BorderLayout.CENTER);
        recipeFoot.add(add, BorderLayout.EAST);

        JPanel recipeCard = Tema.card(new JPanel(new BorderLayout(0, 10)));
        recipeCard.add(head, BorderLayout.NORTH);
        recipeCard.add(gridScroll, BorderLayout.CENTER);
        recipeCard.add(recipeFoot, BorderLayout.SOUTH);

        JButton remove = Tema.button("Seçileni çıkar", Tema.CREAM, Tema.GREEN);
        remove.addActionListener(e -> {
            cart.remove(cartList.getSelectedIndex());
            refreshCart();
        });
        JButton clear = Tema.button("Sepeti boşalt", Tema.CREAM, Tema.GREEN);
        clear.addActionListener(e -> {
            cart.clear();
            refreshCart();
        });
        JButton save = Tema.button("Fişi kaydet", Tema.GREEN, Color.WHITE);
        save.addActionListener(e -> saveReceipt());
        JPanel buttons = new JPanel(new GridLayout(3, 1, 0, 6));
        buttons.setOpaque(false);
        buttons.add(remove);
        buttons.add(clear);
        buttons.add(save);

        cartList.setFont(Tema.BODY);
        cartList.setFixedCellHeight(26);
        JScrollPane cartScroll = new JScrollPane(cartList);
        cartScroll.setPreferredSize(new Dimension(0, 104));
        cartScroll.setBorder(BorderFactory.createLineBorder(Tema.LINE));
        JLabel cartTitle = new JLabel("Sepet");
        cartTitle.setFont(Tema.BOLD);
        cartTitle.setForeground(Tema.GREEN);
        JPanel cartCard = Tema.card(new JPanel(new BorderLayout(10, 6)));
        cartCard.add(cartTitle, BorderLayout.NORTH);
        cartCard.add(cartScroll, BorderLayout.CENTER);
        cartCard.add(buttons, BorderLayout.EAST);
        cartCard.add(cartTotal, BorderLayout.SOUTH);

        JPanel right = new JPanel(new BorderLayout(0, 10));
        right.setBackground(Tema.CREAM);
        right.setBorder(BorderFactory.createEmptyBorder(10, 6, 12, 14));
        right.add(recipeCard, BorderLayout.CENTER);
        right.add(cartCard, BorderLayout.SOUTH);
        return right;
    }

    private static JLabel label(String text) {
        JLabel l = new JLabel(text);
        l.setFont(Tema.BOLD);
        l.setForeground(Tema.INK);
        return l;
    }

    private void filter(String text) {
        String q = text.trim().toLowerCase(TR);
        Recipe keep = recipeList.getSelectedValue();
        recipeModel.clear();
        allRecipes.stream().filter(r -> r.title().toLowerCase(TR).contains(q)).forEach(recipeModel::addElement);
        if (keep != null && recipeModel.contains(keep)) {
            recipeList.setSelectedValue(keep, true);
        } else if (!recipeModel.isEmpty()) {
            recipeList.setSelectedIndex(0);
        }
    }

    private AbstractPricingStrategy strategy() {
        return (AbstractPricingStrategy) strategyBox.getSelectedItem();
    }

    private Recipe currentRecipe() {
        Recipe selected = recipeList.getSelectedValue();
        return selected == null ? null : selected.scaledTo((Integer) servings.getValue());
    }

    /**
     * İşaret değişti. Normal malzemede işareti kaldırmak "istemiyorum" demektir.
     * Temel malzemede (evde var sayılan) işaretlemek "evde yok, al" demektir.
     */
    private void toggle(long ingredientId, boolean wanted) {
        Recipe recipe = currentRecipe();
        boolean staple = recipe != null && recipe.lines().stream()
                .anyMatch(l -> l.ingredient().id() == ingredientId && l.atHome());
        if (staple) {
            if (wanted) {
                bought.add(ingredientId);
            } else {
                bought.remove(ingredientId);
            }
        } else if (wanted) {
            excluded.remove(ingredientId);
        } else {
            excluded.add(ingredientId);
        }
        refresh();
    }

    private boolean wanted(RecipeLine line) {
        long id = line.ingredient().id();
        return line.atHome() ? bought.contains(id) : !excluded.contains(id);
    }

    /** Seçili yemeği kişi sayısına göre ölçekler, çıkarılanları atar ve seçili stratejiyle fiyatlar. */
    private void refresh() {
        Recipe recipe = currentRecipe();
        if (recipe == null) {
            return;
        }
        CartItem item = new CartItem(recipe, excluded, bought);
        PricingResult result = strategy().price(item.lines());

        Map<Long, PricedLine> pricedByIngredient = new HashMap<>();
        if (result instanceof PricingResult.Priced p) {
            p.lines().forEach(l -> pricedByIngredient.put(l.line().ingredient().id(), l));
        }
        List<IngredientTableModel.Row> rows = new ArrayList<>();
        for (RecipeLine line : recipe.lines()) {
            long id = line.ingredient().id();
            rows.add(new IngredientTableModel.Row(line, wanted(line), pricedByIngredient.get(id)));
        }
        table.setRows(rows);

        bigPlate.setIcon(Tema.plate(recipe.slug(), 150));
        title.setText(recipe.title());
        meta.setText(recipe.cookMinutes() + " dk · " + recipe.servings() + " kişi · " + recipe.lines().size() + " malzeme");
        showTotal(result, recipeTotal, recipeNote, "Bu yemek");
    }

    private void addToCart() {
        Recipe recipe = currentRecipe();
        if (recipe != null) {
            cart.add(new CartItem(recipe, excluded, bought));
            refreshCart();
        }
    }

    private void refreshCart() {
        cartModel.clear();
        cart.getItems().forEach(cartModel::addElement);
        if (cart.isEmpty()) {
            cartTotal.setText("Sepet boş.");
            return;
        }
        JLabel ignored = new JLabel();
        showTotal(strategy().price(cart.lines()), cartTotal, ignored, "Sepet toplamı");
    }

    /** Sonucun türüne göre metin yazar. PricingResult mühürlü (sealed) arayüz: üç durumun hepsi ele alınır. */
    private static void showTotal(PricingResult result, JLabel total, JLabel note, String prefix) {
        switch (result) {
            case PricingResult.Priced p -> {
                total.setText(prefix + ": " + p.total().format() + "  ·  "
                        + (p.storeCount() > 1 ? p.storeCount() + " market" : p.singleStoreName()));
                note.setText(p.missing().isEmpty() ? " " : "Hiçbir markette fiyatı yok: " + String.join(", ", p.missingNames()));
            }
            case PricingResult.NotInStore n -> {
                total.setText(prefix + ": hiçbir markette fiyatı yok");
                note.setText("Hiçbir markette fiyatı yok: " + String.join(", ", n.missingNames()));
            }
            case PricingResult.NothingToBuy x -> {
                total.setText(prefix + ": alınacak malzeme yok");
                note.setText(" ");
            }
        }
    }

    private void saveReceipt() {
        if (cart.isEmpty()) {
            JOptionPane.showMessageDialog(this, "Sepet boş. Önce bir yemek ekle.", "Fiş", JOptionPane.INFORMATION_MESSAGE);
            return;
        }
        JFileChooser chooser = new JFileChooser();
        String stamp = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMdd-HHmm"));
        chooser.setSelectedFile(new File("sofra-fis-" + stamp + ".txt"));
        if (chooser.showSaveDialog(this) != JFileChooser.APPROVE_OPTION) {
            return;
        }
        try {
            ReceiptWriter.write(chooser.getSelectedFile().toPath(), cart, strategy());
            JOptionPane.showMessageDialog(this, "Fiş kaydedildi:\n" + chooser.getSelectedFile(), "Fiş",
                    JOptionPane.INFORMATION_MESSAGE);
        } catch (SofraException e) {
            JOptionPane.showMessageDialog(this, e.getMessage(), "Fiş kaydedilemedi", JOptionPane.ERROR_MESSAGE);
        }
    }
}
