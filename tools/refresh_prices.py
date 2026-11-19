"""Fiyat yenileme: AYNI ürünlerin bugünkü fiyatını çeker (store_chain zincirlerinin hepsinde). Ürün, tarif ve eşleme değişmez.

İki kip:
  Göç kipi:   python tools/refresh_prices.py <çıktı.json> <çıktı.sql>
              Ürün listesi V8, V11, V12 ve V21 göçlerinden gelir. Çıktı yeni bir Flyway göçüdür (V20 böyle üretildi).
              Yeni ürün bağlayan göç eklenirse FILES'a ekle.
  Canlı kipi: python tools/refresh_prices.py --canli <urunler.tsv> <çıktı.json> <çıktı.sql>
              Ürün listesi veritabanından gelir (external_id<TAB>title). Çıktı tek işlemlik SQL'dir; yalnız o
              veritabanına uygulanır, göç değildir. scripts/fiyat-yenile.ps1 bunu çalıştırır.
Kibar: saniyede 1 istek, ürün başına tek arama (ürün adıyla).
Ürün o zincirde artık 5 km içinde satılmıyorsa fiyatı silinir: eski fiyat yeni tarihle görünmesin.
"""
import json
import re
import sys
import time
import urllib.request
from datetime import datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from harvest_prices import HEADERS, LAT, LON, DIST, SOURCE  # noqa: E402

MIG = Path(__file__).parent.parent / "src/main/resources/db/migration"
FILES = ["V8__tohum_2026_10_16_3.sql", "V11__sporcu_ve_etiket.sql", "V12__kategoriler.sql",
         "V21__satilan_urune_esleme.sql"]
PAIR = re.compile(r"INSERT INTO price_snapshot .*?WHERE p\.external_id = '([^']+)' AND c\.code = '([a-z0-9_]+)'")
# store_chain tablosundaki zincirler. Aynı ürün artık başka zincirde satılıyorsa o fiyat da alınır (gerçek veri).
CHAINS = {"a101", "bim", "carrefour", "hakmar", "migros", "sok", "tarim_kredi"}
PRODUCT = re.compile(r"\('([0-9A-Za-z_-]+)', '((?:[^']|'')*)', ")
# Canlı kipte ürünlerin bu oranından azı bulunursa hiçbir şey yazılmaz: API ya da ağ sorunu fiyatları silmesin.
MIN_FOUND_RATIO = 0.6


def q(s):
    return "'" + str(s).replace("\\", "\\\\").replace("'", "''") + "'"


def old_pairs():
    pairs, titles = set(), {}
    for f in FILES:
        text = (MIG / f).read_text(encoding="utf-8")
        pairs |= set(PAIR.findall(text))
        for line in text.splitlines():
            if "product (external_id" in line or line.startswith("  ("):
                for eid, title in PRODUCT.findall(line):
                    titles.setdefault(eid, title.replace("''", "'"))
    return pairs, titles


def search(title):
    body = json.dumps({"keywords": title, "pages": 0, "size": 48, "latitude": LAT, "longitude": LON,
                       "distance": DIST}).encode()
    data = json.load(urllib.request.urlopen(urllib.request.Request(SOURCE, data=body, headers=HEADERS), timeout=20))
    time.sleep(1.0)
    return data.get("content", [])


def fetch(ids, titles, search_fn=search):
    """Her ürünü adıyla arar; aynı id'li sonucun zincir başına en ucuz deposunu alır. (found, bulunan_ürün_sayısı)."""
    found, hits = {}, 0
    for n, eid in enumerate(ids, 1):
        hit = next((p for p in search_fn(titles[eid]) if p["id"] == eid), None)
        if hit:
            hits += 1
            for d in hit.get("productDepotInfoList", []):
                key = (eid, d["marketAdi"])
                if d["marketAdi"] in CHAINS and (key not in found or d["price"] < found[key]["price"]):
                    found[key] = {"external_id": eid, "chain": d["marketAdi"], "depot": d["depotName"],
                                  "price": d["price"], "unit_price": d.get("unitPrice"), "index_time": d["indexTime"]}
        print(f"{n}/{len(ids)} {eid} {'bulundu' if hit else 'YOK'}", flush=True)
    return found, hits


def sql_time(r):
    return datetime.strptime(r["index_time"], "%d.%m.%Y %H:%M").strftime("%Y-%m-%d %H:%M:00")


def insert_select(r):
    return (f"SELECT p.id, c.id, {q(r['depot'])}, {round(r['price'] * 100)}, "
            f"{q(r['unit_price']) if r.get('unit_price') else 'NULL'}, {q(sql_time(r))} FROM product p, store_chain c "
            f"WHERE p.external_id = {q(r['external_id'])} AND c.code = {q(r['chain'])}")


def write_json(path, fetched, rows, **extra):
    json.dump({"fetched_at": fetched, "source": SOURCE, "location": {"lat": LAT, "lon": LON, "distance_km": DIST},
               **extra, "refreshed": rows}, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=1)


def live_sql(rows, fetched):
    """Canlı veritabanı için tek işlem: yeni fiyatı ekler (aynı tarihli satır varsa eklemez), bugün bulunmayan
    ürün-zincir çiftinin bütün satırlarını siler. Eski tarihli satırlar geçmiş olarak kalır; uygulama en yenisini seçer."""
    out = [f"-- Üretildi: tools/refresh_prices.py --canli ({fetched}). Kaynak: marketfiyati.org.tr.",
           "-- Göç değildir. Yalnız bu veritabanına uygulanır.",
           "START TRANSACTION;",
           "CREATE TEMPORARY TABLE yeni_cift (external_id VARCHAR(40) NOT NULL, code VARCHAR(20) NOT NULL, "
           "PRIMARY KEY (external_id, code)) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;"]
    for r in rows:
        out.append(f"INSERT INTO yeni_cift VALUES ({q(r['external_id'])}, {q(r['chain'])});")
    out.append("DELETE s FROM price_snapshot s JOIN product p ON p.id = s.product_id "
               "JOIN store_chain c ON c.id = s.chain_id "
               "LEFT JOIN yeni_cift y ON y.external_id = p.external_id AND y.code = c.code WHERE y.code IS NULL;")
    for r in rows:
        out.append("INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, "
                   f"index_time) {insert_select(r)} AND NOT EXISTS (SELECT 1 FROM price_snapshot s "
                   f"WHERE s.product_id = p.id AND s.chain_id = c.id AND s.index_time = {q(sql_time(r))});")
    out += ["DROP TEMPORARY TABLE yeni_cift;", "COMMIT;"]
    return "\n".join(out) + "\n"


def read_tsv(path):
    titles = {}
    for line in Path(path).read_text(encoding="utf-8").splitlines():
        if line.strip():
            eid, title = line.split("\t", 1)
            titles[eid] = title
    return titles


def main_live(tsv, out_json, out_sql, search_fn=search):
    titles = read_tsv(tsv)
    ids = sorted(titles)
    if not ids:
        sys.exit("ürün listesi boş")
    found, hits = fetch(ids, titles, search_fn)
    if hits < MIN_FOUND_RATIO * len(ids):
        sys.exit(f"DURDU: {len(ids)} üründen yalnız {hits} bulundu (eşik %{int(MIN_FOUND_RATIO * 100)}). "
                 "Hiçbir şey yazılmadı.")
    fetched = datetime.now().isoformat(timespec="seconds")
    rows = sorted(found.values(), key=lambda r: (r["external_id"], r["chain"]))
    write_json(out_json, fetched, rows, products=len(ids), products_found=hits)
    Path(out_sql).write_text(live_sql(rows, fetched), encoding="utf-8", newline="\n")
    print(f"ürün: {len(ids)}, bulunan: {hits}, fiyat çifti: {len(rows)}")


def main(out_json, out_sql):
    pairs, titles = old_pairs()
    ids = sorted({eid for eid, _ in pairs})
    missing_title = [i for i in ids if i not in titles]
    if missing_title:
        sys.exit(f"başlık bulunamadı: {missing_title}")
    found, _ = fetch(ids, titles)
    fetched = datetime.now().isoformat(timespec="seconds")
    rows = sorted(found.values(), key=lambda r: (r["external_id"], r["chain"]))
    write_json(out_json, fetched, rows, old_pairs=len(pairs))
    out = [f"-- Üretildi: tools/refresh_prices.py ({fetched}). Kaynak: marketfiyati.org.tr.",
           "-- Yalnız fiyat yenilenir: aynı ürünler. Ürün, tarif ve eşleme değişmez.",
           f"-- Eski {len(pairs)} ürün-zincir çifti; bugün {len(rows)} çift bulundu "
           f"({len(set(found) & pairs)} eski, {len(set(found) - pairs)} yeni zincir). Bulunmayanın fiyatı silinir.",
           "DELETE FROM price_snapshot;", ""]
    for r in rows:
        out.append("INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, "
                   f"index_time) {insert_select(r)};")
    Path(out_sql).write_text("\n".join(out) + "\n", encoding="utf-8", newline="\n")
    print(f"çift: eski {len(pairs)}, yenilenen {len(rows)}")


if __name__ == "__main__":
    if sys.argv[1] == "--canli":
        main_live(sys.argv[2], sys.argv[3], sys.argv[4])
    else:
        main(sys.argv[1], sys.argv[2])
