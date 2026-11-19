package com.sofra.masaustu;

import com.sofra.domain.RecipeLine;
import com.sofra.pricing.PricedLine;
import java.util.ArrayList;
import java.util.List;
import java.util.function.BiConsumer;
import javax.swing.table.AbstractTableModel;

/**
 * Malzeme tablosu. İlk sütun onay kutusu: işareti kaldırılan malzeme sepete girmez.
 * Swing'in AbstractTableModel sınıfından türer; Swing tabloyu bu metotları çağırarak çizer (çok biçimlilik).
 */
final class IngredientTableModel extends AbstractTableModel {

    /** Tablonun bir satırı. priced boşsa malzeme fiyatlanmadı (evde var, çıkarıldı ya da mağazada yok). */
    record Row(RecipeLine line, boolean wanted, PricedLine priced) {
    }

    private static final String[] COLUMNS = {"Al", "Malzeme", "Tarifte", "Markette alınacak", "Mağaza", "Tutar"};

    private final List<Row> rows = new ArrayList<>();
    private final BiConsumer<Long, Boolean> onToggle;

    IngredientTableModel(BiConsumer<Long, Boolean> onToggle) {
        this.onToggle = onToggle;
    }

    void setRows(List<Row> newRows) {
        rows.clear();
        rows.addAll(newRows);
        fireTableDataChanged();
    }

    @Override
    public int getRowCount() {
        return rows.size();
    }

    @Override
    public int getColumnCount() {
        return COLUMNS.length;
    }

    @Override
    public String getColumnName(int column) {
        return COLUMNS[column];
    }

    @Override
    public Class<?> getColumnClass(int column) {
        return column == 0 ? Boolean.class : String.class;
    }

    /** Her satır işaretlenebilir. Temel malzemeyi (zeytinyağı, tuz) işaretlemek "evde yok, al" demektir. */
    @Override
    public boolean isCellEditable(int row, int column) {
        return column == 0;
    }

    @Override
    public Object getValueAt(int row, int column) {
        Row r = rows.get(row);
        return switch (column) {
            case 0 -> r.wanted();
            case 1 -> r.line().ingredient().name();
            case 2 -> r.line().quantityText();
            case 3 -> buyText(r);
            case 4 -> r.priced() == null ? "" : r.priced().offer().chain().name();
            default -> r.priced() == null ? "" : r.priced().lineTotal().format();
        };
    }

    @Override
    public void setValueAt(Object value, int row, int column) {
        if (column == 0 && value instanceof Boolean wanted) {
            onToggle.accept(rows.get(row).line().ingredient().id(), wanted);
        }
    }

    private static String buyText(Row r) {
        if (!r.wanted()) {
            return r.line().atHome() ? "Evde var sayılır (yoksa işaretle, alınır)" : "Çıkarıldı (istenmiyor)";
        }
        return r.priced() == null ? "Hiçbir markette fiyatı yok" : r.priced().buyText();
    }
}
