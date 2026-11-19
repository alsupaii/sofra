"""Fiyat yenileme: veritabanındaki AYNI ürünlerin bugünkü fiyatını çeker (store_chain zincirlerinin hepsinde). Ürün, tarif ve eşleme değişmez.
Kullanım: python tools/refresh_prices.py <çıktı.json> <çıktı.sql>
Kaynak ürün listesi: V8, V11, V12 ve V21 göçlerindeki price_snapshot satırları. Yeni ürün bağlayan göç eklenirse FILES'a ekle.
Kibar: saniyede 1 istek, ürün başına tek arama (ürün adıyla).
Ürün o zincirde artık 5 km içinde satılmıyorsa satırı yazılmaz: eski fiyat yeni tarihle görünmesin.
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


def main(out_json, out_sql):
    pairs, titles = old_pairs()
    ids = sorted({eid for eid, _ in pairs})
    missing_title = [i for i in ids if i not in titles]
    if missing_title:
        sys.exit(f"başlık bulunamadı: {missing_title}")
    found = {}
    for n, eid in enumerate(ids, 1):
        hit = next((p for p in search(titles[eid]) if p["id"] == eid), None)
        if hit:
            for d in hit.get("productDepotInfoList", []):
                key = (eid, d["marketAdi"])
                if d["marketAdi"] in CHAINS and (key not in found or d["price"] < found[key]["price"]):
                    found[key] = {"external_id": eid, "chain": d["marketAdi"], "depot": d["depotName"],
                                  "price": d["price"], "unit_price": d.get("unitPrice"), "index_time": d["indexTime"]}
        print(f"{n}/{len(ids)} {eid} {'bulundu' if hit else 'YOK'}", flush=True)
    fetched = datetime.now().isoformat(timespec="seconds")
    rows = sorted(found.values(), key=lambda r: (r["external_id"], r["chain"]))
    json.dump({"fetched_at": fetched, "source": SOURCE, "location": {"lat": LAT, "lon": LON, "distance_km": DIST},
               "old_pairs": len(pairs), "refreshed": rows}, open(out_json, "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    out = [f"-- Üretildi: tools/refresh_prices.py ({fetched}). Kaynak: marketfiyati.org.tr.",
           "-- Yalnız fiyat yenilenir: aynı ürünler. Ürün, tarif ve eşleme değişmez.",
           f"-- Eski {len(pairs)} ürün-zincir çifti; bugün {len(rows)} çift bulundu "
           f"({len(set(found) & pairs)} eski, {len(set(found) - pairs)} yeni zincir). Bulunmayanın fiyatı silinir.",
           "DELETE FROM price_snapshot;", ""]
    for r in rows:
        ts = datetime.strptime(r["index_time"], "%d.%m.%Y %H:%M").strftime("%Y-%m-%d %H:%M:00")
        out.append("INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, "
                   f"index_time) SELECT p.id, c.id, {q(r['depot'])}, {round(r['price'] * 100)}, "
                   f"{q(r['unit_price']) if r.get('unit_price') else 'NULL'}, {q(ts)} FROM product p, store_chain c "
                   f"WHERE p.external_id = {q(r['external_id'])} AND c.code = {q(r['chain'])};")
    Path(out_sql).write_text("\n".join(out) + "\n", encoding="utf-8", newline="\n")
    print(f"çift: eski {len(pairs)}, yenilenen {len(rows)}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
