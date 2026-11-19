"""refresh_prices.py kontrolü. İnternet kullanmaz (sahte arama). Çalıştır: python tools/test_refresh_prices.py"""
import json
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import refresh_prices as rp  # noqa: E402

ROOT = Path(__file__).parent.parent


def depot(chain, price, t="19.11.2026 11:30"):
    return {"marketAdi": chain, "depotName": f"{chain} depo", "price": price, "unitPrice": None, "indexTime": t}


def fake_search(catalog):
    return lambda title: catalog.get(title, [])


def test_migration_rows_unchanged():
    """Yeniden düzenleme V20'nin satırlarını değiştirmemeli: kayıtlı 19.11 verisi aynı INSERT satırlarını verir."""
    data = json.loads((ROOT / "data/snapshot/2026-11-19-yenileme.json").read_text(encoding="utf-8"))
    v20 = (rp.MIG / "V20__fiyat_yenileme_2026_11_19.sql").read_text(encoding="utf-8").splitlines()
    want = [line for line in v20 if line.startswith("INSERT")]
    got = ["INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, "
           f"index_time) {rp.insert_select(r)};" for r in data["refreshed"]]
    assert got == want, "V20 satırları değişti"


def test_live_keeps_cheapest_depot_and_known_chains():
    catalog = {"Süt 1 L": [{"id": "A1", "productDepotInfoList": [depot("carrefour", 40.0), depot("carrefour", 38.5),
                                                                  depot("bilinmeyen", 1.0)]}]}
    found, hits = rp.fetch(["A1"], {"A1": "Süt 1 L"}, fake_search(catalog))
    assert hits == 1
    assert list(found) == [("A1", "carrefour")] and found[("A1", "carrefour")]["price"] == 38.5


def test_live_aborts_when_too_few_found():
    with tempfile.TemporaryDirectory() as d:
        tsv = Path(d) / "u.tsv"
        tsv.write_text("A1\tSüt 1 L\nB2\tYoğurt\nC3\tPeynir\n", encoding="utf-8")
        catalog = {"Süt 1 L": [{"id": "A1", "productDepotInfoList": [depot("bim", 30.0)]}]}
        try:
            rp.main_live(tsv, Path(d) / "o.json", Path(d) / "o.sql", fake_search(catalog))
        except SystemExit as e:
            assert "DURDU" in str(e)
        else:
            raise AssertionError("1/3 bulununca durmalıydı")
        assert not (Path(d) / "o.sql").exists(), "durunca SQL yazılmamalı"


def test_live_sql_is_one_transaction_and_deletes_unfound_pairs():
    rows = [{"external_id": "A1", "chain": "bim", "depot": "x'y", "price": 30.0, "unit_price": None,
             "index_time": "19.11.2026 11:30"}]
    sql = rp.live_sql(rows, "2026-11-20T01:00:00")
    lines = [s for s in sql.splitlines() if not s.startswith("--")]
    assert lines[0] == "START TRANSACTION;" and lines[-1] == "COMMIT;"
    assert "LEFT JOIN yeni_cift" in sql and "WHERE y.code IS NULL" in sql
    assert "'x''y'" in sql, "tırnak kaçmalı"
    assert "NOT EXISTS" in sql, "aynı tarihli satır iki kez eklenmemeli"
    assert sql.index("DELETE s FROM price_snapshot") < sql.index("INSERT INTO price_snapshot")


if __name__ == "__main__":
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_")]
    for t in tests:
        t()
        print("ok", t.__name__)
    print(f"{len(tests)}/{len(tests)} geçti")
