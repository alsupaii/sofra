"""V11 göçü: tarif etiketleri + 3 sporcu tarifi (Samet 16.10, 4. tur).
Kullanım: python tools/make_v11.py data/snapshot/2026-10-16-4-sporcu.json src/main/resources/db/migration/V11__sporcu_ve_etiket.sql

V10'dan sonra tohum göçü silme yapamaz (siparişler tarif ve ürüne bağlı): yalnız INSERT.
Uygulama tek mağazaya bağlı (CarrefourSA). Yeni malzemelerde yalnız o mağazanın fiyatı yazılır.
Gram karşılıkları ve varsayımlar: docs/olculer.md.
"""
import json
import sys
from datetime import datetime

SRC, DST = sys.argv[1], sys.argv[2]
STORE = "carrefour"
data = json.load(open(SRC, encoding="utf-8"))

KEYWORD_TO_INGREDIENT = {"bulgur": "Bulgur", "yoğurt": "Yoğurt", "yulaf ezmesi": "Yulaf ezmesi", "muz": "Muz",
                         "keten tohumu": "Keten tohumu", "chia": "Chia tohumu", "fıstık ezmesi": "Fıstık ezmesi",
                         "kakao": "Kakao", "bal": "Bal"}
NEW_STAPLES = ["Köri"]
LOOSE = {"Muz"}  # tartıyla satılır: kullanılan gram x kilo fiyatı

TAGS = {
    "doyurucu": ["etli-kuru-fasulye", "etsiz-kuru-fasulye", "sehriyeli-pirinc-pilavi", "tavuk-sote",
                 "zencefilli-soya-soslu-tavuk", "kavurmali-pizza", "sucuklu-pizza", "tavuklu-pizza", "sebzeli-pizza",
                 "ramen", "bulgurlu-tavuk"],
    "saglikli": ["mercimek-corbasi", "menemen", "etsiz-kuru-fasulye", "tavuk-sote", "bulgurlu-tavuk",
                 "protein-dolu-puding", "fit-nugget"],
    "sporcu": ["bulgurlu-tavuk", "protein-dolu-puding", "fit-nugget"],
    "tatli": ["firin-sutlac", "protein-dolu-puding"],
}

COMMONS = "https://commons.wikimedia.org/wiki/File:"
# (slug, başlık, dakika, kişi, adımlar, kaynak adı, kaynak, foto, yazar, lisans, foto kaynağı, satırlar)
# satır: (malzeme, sayı, birim, kullanılan miktar g/ml/adet; 0 = evde var)
RECIPES = [
    ("bulgurlu-tavuk", "Bulgurlu tavuk", 40, 1, [
        "Tavuğu küp doğra. Yoğurt, zeytinyağı, tuz, karabiber ve toz biberle karıştır.",
        "Kabı kapat, buzdolabında 15-20 dakika beklet. Vaktin yoksa bu adımı atla.",
        "Soğanı ince doğra. Küçük bir tencerede sıvı yağda yumuşat.",
        "Salçayı ve bulguru ekle, 2-3 dakika kavur.",
        "2 su bardağı su ekle. Kapağı kapat, bulgur suyu çekene kadar pişir.",
        "Ocağı kapat. Bulgur kapağı kapalı demlensin.",
        "Tavuğu kızgın tavada, içi pişene kadar sotele.",
        "Bulguru tabağa al, tavuğu üstüne koy."],
     "yemek.com", "https://yemek.com/tarif/bulgurlu-tavuk/", "bulgurlu-tavuk.jpg", "E4024", "CC BY-SA 4.0",
     COMMONS + "Tavuk_ve_bulgur_pilav%C4%B1.jpg", [
        ("Tavuk göğsü", 150, "g", 150), ("Yoğurt", 1, "yemek kaşığı", 15), ("Bulgur", 1, "çay bardağı", 80),
        ("Soğan", 0.5, "adet orta boy", 60), ("Domates salçası", 1, "tatlı kaşığı", 5),
        ("Zeytinyağı", 2, "yemek kaşığı", 0), ("Sıvı yağ", 2, "yemek kaşığı", 0),
        ("Toz kırmızı biber", 1, "çay kaşığı", 0), ("Tuz", 2, "çay kaşığı", 0), ("Karabiber", 2, "çay kaşığı", 0)]),
    ("protein-dolu-puding", "Protein dolu puding", 10, 4, [
        "Muzu soy, dilimle.",
        "Muzu, keten tohumunu, chia tohumunu, fıstık ezmesini, kakaoyu ve sütü robota koy.",
        "Pürüzsüz olana kadar çek.",
        "Karışımı kaselere paylaştır.",
        "Üstüne yoğurt ve bal ekle, hemen servis et."],
     "yemek.com", "https://yemek.com/tarif/protein-dolu-puding/", "protein-dolu-puding.jpg", "Annapowell",
     "CC BY-SA 4.0", COMMONS + "Chocolate_Green_Smoothie_Bowl.jpg", [
        ("Muz", 1, "adet büyük boy", 200), ("Keten tohumu", 60, "g", 60), ("Chia tohumu", 50, "g", 50),
        ("Fıstık ezmesi", 2, "yemek kaşığı", 30), ("Kakao", 25, "g", 25), ("Süt", 2, "su bardağı", 400),
        ("Yoğurt", 1, "yemek kaşığı", 15), ("Bal", 1, "tatlı kaşığı", 7)]),
    ("fit-nugget", "Fit nugget", 45, 2, [
        "Fırını 200 °C'ye ısıt. Tavuğu ince şeritler halinde kes.",
        "Üç kase hazırla. Birincide yumurtayı zeytinyağıyla çırp.",
        "İkincide yulafı bir tutam pul biberle karıştır. Üçüncüde unu tuz ve baharatlarla karıştır.",
        "Her şeridi önce una, sonra yumurtaya, en son yulafa bula.",
        "Şeritleri yağlı kâğıt serili tepsiye diz.",
        "Yaklaşık 25 dakika, üstü kızarana kadar pişir."],
     "yemek.com", "https://yemek.com/tarif/fit-nugget/", "fit-nugget.jpg", "K1234567890y", "CC0",
     COMMONS + "Some_chicken_nuggets.jpg", [
        ("Tavuk göğsü", 1, "adet", 250), ("Yumurta", 1, "adet", 1), ("Yulaf ezmesi", 1, "kase", 80),
        ("Un", 1, "yemek kaşığı", 0), ("Zeytinyağı", 1, "yemek kaşığı", 0), ("Tuz", 0.5, "çay kaşığı", 0),
        ("Pul biber", 1, "çay kaşığı", 0), ("Karabiber", 1, "çay kaşığı", 0), ("Köri", 1, "çay kaşığı", 0)]),
]


def q(text):
    return "'" + str(text).replace("\\", "\\\\").replace("'", "''") + "'"


def kurus(price):
    return int(round(price * 100))


def timestamp(text):
    return datetime.strptime(text, "%d.%m.%Y %H:%M").strftime("%Y-%m-%d %H:%M:00")


out = ["-- Üretildi: tools/make_v11.py. Kaynak: " + SRC.replace("\\", "/") + " (marketfiyati.org.tr, "
       + data["fetched_at"] + ").",
       "-- Samet 16.10 (4. tur): sporcu tarifleri ve tanıtımdaki \"ne olsun?\" sorusu için tarif etiketleri.",
       "-- Yalnız ekleme: V10'dan sonra siparişler tarif ve ürüne bağlı.", "",
       "CREATE TABLE recipe_tag (",
       "  recipe_id BIGINT NOT NULL,",
       "  tag       ENUM('doyurucu', 'saglikli', 'sporcu', 'tatli') NOT NULL,",
       "  PRIMARY KEY (recipe_id, tag),",
       "  INDEX idx_recipe_tag_tag (tag),",
       "  CONSTRAINT fk_tag_recipe FOREIGN KEY (recipe_id) REFERENCES recipe (id)",
       ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;", ""]

out.append("INSERT INTO ingredient (name, is_staple) VALUES")
names = list(KEYWORD_TO_INGREDIENT.values())
rows = [f"  ({q(n)}, FALSE)" for n in names] + [f"  ({q(n)}, TRUE)" for n in NEW_STAPLES]
out.append(",\n".join(rows) + ";")
out.append("")

for kw, ing in KEYWORD_TO_INGREDIENT.items():
    picks = [p for p in data["ingredients"][kw] if p["chain"] == STORE]
    if not picks:
        sys.exit(f"{kw}: {STORE} fiyatı yok")
    p = picks[0]
    weighed = "TRUE" if ing in LOOSE else "FALSE"
    out.append("INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES "
               f"({q(p['external_id'])}, {q(p['title'])}, {q(p['brand'] or '')}, {q(p['pack_label'])}, {weighed}) "
               "ON DUPLICATE KEY UPDATE id = id;")
    out.append("INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, product p "
               f"WHERE i.name = {q(ing)} AND p.external_id = {q(p['external_id'])};")
    out.append("INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) "
               f"SELECT p.id, c.id, {q(p['depot'])}, {kurus(p['price'])}, {q(p['unit_price'] or '')}, "
               f"{q(timestamp(p['index_time']))} FROM product p, store_chain c "
               f"WHERE p.external_id = {q(p['external_id'])} AND c.code = {q(STORE)};")
out.append("")

for (slug, title, minutes, servings, steps, src_name, src_url, photo, author, lic, photo_src, lines) in RECIPES:
    method = "CONCAT_WS(CHAR(10 USING utf8mb4), " + ", ".join(q(s) for s in steps) + ")"
    out.append("INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, "
               "photo_file, photo_author, photo_license, photo_source_url) VALUES "
               f"({q(slug)}, {q(title)}, {minutes}, {servings}, {method}, {q(src_name)}, {q(src_url)}, {q(photo)}, "
               f"{q(author)}, {q(lic)}, {q(photo_src)});")
    for n, (ing, amount, unit, used) in enumerate(lines, 1):
        out.append("INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) "
                   f"SELECT r.id, i.id, {n}, {amount}, {q(unit)}, {used} FROM recipe r, ingredient i "
                   f"WHERE r.slug = {q(slug)} AND i.name = {q(ing)};")
    out.append("")

for tag, slugs in TAGS.items():
    out.append(f"INSERT INTO recipe_tag (recipe_id, tag) SELECT id, {q(tag)} FROM recipe WHERE slug IN ("
               + ", ".join(q(s) for s in slugs) + ");")

open(DST, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
print(DST, len(out), "satır")
