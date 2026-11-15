"""Tek seferlik fiyat anlık görüntüsü. Kibar: saniyede 1 istek, tek konum, kelime başına en çok 3 sayfa.
Kullanım: python tools/harvest_prices.py <çıktı.json>
Filtre kontrolü: python tools/test_harvest_filter.py
"""
import json
import re
import sys
import time
import urllib.request
from datetime import datetime

LAT, LON, DIST = 41.0165, 29.1245, 5
SOURCE = "https://api.marketfiyati.org.tr/api/v2/search"
HEADERS = {
    "content-type": "application/json",
    "user-agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/138.0 Safari/537.36",
}
# anahtar kelime: (başlıkta HEPSİ geçmesi gereken kelimeler, paket alt sınırı, üst sınırı (g, ml ya da adet),
#                  ek dışlama kelimeleri)
INGREDIENTS = {
    "kuru fasulye": (("fasulye",), 400, 1100, ()),
    "kuru soğan": (("soğan",), 900, 2100, ()),
    "dana kuşbaşı": (("dana", "kuşbaşı"), 250, 1000, ()),
    "tereyağı": (("tereyağı",), 100, 260, ("margarin",)),
    "biber salçası": (("biber", "salça"), 150, 1000, ()),
    "domates salçası": (("domates", "salça"), 150, 1000, ("biber",)),
    "süt": (("süt",), 900, 1100, ("tozu", "sütlü", "kakao", "çikolata", "muz", "çilek", "kahve", "bebek", "keçi",
                                 "laktozsuz")),
    # 16.10: 3 yeni tarif için. Sebzede yalnız dökme kilo ürünü alınır (kokteyl, rende, dondurulmuş değil).
    "domates": (("domates",), 900, 1100, ("salça", "rende", "doğranmış", "püre", "kokteyl", "şeker", "salkım",
                                          "kahvaltılık", "sivri", "turuncu", "kurutulmuş", "sos", "turşuluk",
                                          "atıştırmalık")),
    "patates": (("patates",), 900, 2600, ("cips", "dondurulmuş", "parmak", "çubuk", "çıtır", "kızartmalık", "jumbo",
                                          "püre", "baharat", "superfresh")),
    "havuç": (("havuç",), 300, 1100, ("suyu", "tarator", "püre", "kefir", "elma", "portakal")),
    "sivri biber": (("sivri", "biber"), 200, 1100, ("kıl", "turşu", "közlenmiş", "salça")),
    "yumurta": (("yumurta",), 6, 30, ("bıldırcın", "omega")),
    "kırmızı mercimek": (("kırmızı", "mercimek"), 900, 1100, ("çorba",)),
    "pirinç": (("pirinç",), 900, 1100, ("basmati", "esmer", "esmerim", "unu", "glutensiz", "sütlaç", "kırık")),
    "arpa şehriye": (("arpa", "şehriye"), 400, 600, ("glutensiz", "risoni", "iri")),
    # 16.10 (2): tavuk sote, sütlaç, pizza, ramen. Zorunlu kelimede demet = "biri yeter" (göğüs, bonfile ya da fileto).
    "tavuk göğüs": ((("göğüs", "bonfile", "fileto"),), 500, 1100, ("dana", "hindi", "acılı", "ızgara", "dilimli")),
    "kapya biber": (("kapya",), 900, 1100, ("turşu", "közlenmiş", "salça")),
    "toz şeker": (("toz", "şeker"), 900, 5100, ("pudra", "esmer", "küp")),
    "buğday nişastası": (("nişastası",), 100, 600, ("mısır",)),
    "un": ((("un", "unu"),), 900, 5100, ("glutensiz", "tahıllı", "esmer", "karışım", "organik", "mısır", "pirinç",
                                         "nohut", "galeta", "kepek", "tam buğday", "çavdar", "badem")),
    # "kuru maya" araması Migros'u bulmuyor; "instant maya" da kuru mayadır (16.10).
    "maya": (("maya",), 25, 120, ("yaş", "ekşi", "ayran", "yoğurt")),
    "rendelenmiş domates": (("rendelenmiş", "domates"), 300, 750, ()),
    "domates püresi": (("domates", "püresi"), 150, 750, ()),
    "kaşar peyniri": (("kaşar",), 200, 1000, ("dilim", "laktozsuz", "tost")),
    "mozarella": (("mozzarella",), 100, 650, ("pizza", "sandviç", "çubuk", "past", "suda", "top", "jambon")),
    # "Adana Sucuk 1 Kg" CarrefourSA'da 21,90 ₺ geldi: şarküteri 100 g fiyatı gibi, kilo değil (16.10).
    "sucuk": (("sucuk",), 150, 1000, ("piliç", "hindi", "adana")),
    "mısır konservesi": (("mısır",), 150, 650, ("çerez", "koçan", "patlamış", "unu", "nişasta", "gevreği", "yağı")),
    "dilimli zeytin": (("dilimli", "zeytin"), 100, 1100, ("salata",)),
    "sarımsak": (("sarımsak",), 150, 1100, ("turşu", "toz", "şampuan", "cips", "peynir", "çeşni", "keratin")),
    "noodle": (("noodle",), 60, 400, ("bardak",)),
    "soya sosu": (("soya",), 100, 800, ("filiz", "süt", "fasulye")),
    "zencefil": (("zencefil",), 100, 1100, ("toz", "çay", "turşu", "reçel", "gazoz", "şampuan", "duş", "zerdeçal")),
    "yeşil soğan": (("yeşil", "soğan"), 1, 1, ()),
    "susam yağı": (("susam", "yağı"), 100, 300, ()),
    "soya filizi": (("soya", "filizi"), 80, 500, ()),
    # 16.10 (3): Samet'in fotoğrafını verdiği yemekler (fırın sütlaç, 3 pizza, soya soslu tavuk, yeni tavuk sote).
    "kültür mantarı": ((("mantar", "mantarı"),), 250, 550, ("kuru", "kestane", "dilim", "cam", "çorba", "sos", "trüf",
                                                            "cips", "çerez", "pizza", "makarna", "fusilli", "tava",
                                                            "kremalı", "zeytinyağı", "salata", "istiridye")),
    "kavurma": (("kavurma",), 90, 1000, ("kuzu", "sacı", "hindi", "piliç")),
    "krema": (("krema",), 180, 1000, ("ekşi", "bitkisel", "smetana", "kakaolu", "grissini", "az", "kremi", "pestolu", "soslu")),
    "esmer şeker": ((("esmer", "kahverengi"), "şeker"), 400, 1100, ("küp",)),
    # kemiksiz tavuk but: markette "pirzola" ya da "but ızgara" adıyla satılır
    "pirzola": (("pirzola",), 800, 1100, ("kuzu", "hindi", "dana", "soslu", "dondurulmuş", "donuk")),
    "but ızgara": (("but", "ızgara"), 800, 1100, ("dondurulmuş", "donuk", "soslu")),
    "mor soğan": (("mor", "soğan"), 900, 1100, ()),
    "kabak": (("kabak",), 900, 1100, ("çekirdeği", "çekirdekli", "dolmalık", "kırmızı", "bal", "mücver", "sabun",
                                      "yağı", "top")),
    # 16.10 (4): sporcu tarifleri (bulgurlu tavuk, protein dolu puding, fit nugget)
    "bulgur": (("pilavlık", "bulgur"), 900, 2600, ("organik", "siyez", "esmer")),
    "yoğurt": (("yoğurt",), 150, 1000, ("meyve", "meyveli", "çilek", "çilekli", "laktozsuz", "aroma", "süzme",
                                        "probiyotik", "kefir", "içecek", "keçi", "organik")),
    "yulaf ezmesi": (("yulaf", "ezmesi"), 250, 700, ("glutensiz", "organik", "kakaolu", "meyveli")),
    "muz": (("muz",), 900, 1100, ("süt", "püre", "bebek", "aroma", "baby", "kurusu", "cips")),
    "keten tohumu": (("keten", "tohumu"), 200, 1100, ("organik", "un", "unu")),
    "chia": (("chia",), 80, 600, ("bar", "barı", "kurabiye", "gevreği", "meyve", "glutensiz")),
    "fıstık ezmesi": (("fıstık", "ezmesi"), 250, 500, ("kakao", "çikolata", "çikolatalı", "karamel", "karamelli")),
    "kakao": (("kakao",), 50, 200, ("algida", "nogger", "parçacık", "parçacıkları", "organik", "glutensiz", "max",
                                    "keyif", "sandwich", "adet", "gofret", "kremalı", "bisküvi", "kek", "çikolata",
                                    "süt", "içecek", "puding")),
    # "Çiçek Balı" gibi adlar: "bal" ya da "balı" yeter
    "bal": ((("bal", "balı"),), 300, 1000, ("sabun", "kurabiye", "kabağı", "püre", "gevrek", "knusper", "petek",
                                            "karakovan", "tüp")),
    # 17.10 (5): etli, tavuklu, balık, sporcu, tatlı, sağlıklı, vegan kategorileri. Yalnız CarrefourSA kullanılır.
    "karaciğer": (("karaciğer",), 400, 1100, ("tavuk", "piliç", "kuzu")),
    "pastırma": (("pastırma", ("çemeni", "çemensiz")), 70, 200, ()),
    "makarna": (("makarna",), 400, 600, ("glutensiz", "yumurtalı", "boncuk", "fiyonk", "dirsek", "fırın", "arpa",
                                         "kepekli", "tam", "organik", "baby", "nohut", "mercimek", "spagetti")),
    "ton balığı": (("ton", "balığı"), 150, 330, ("acılı", "soslu", "salata", "mısırlı", "fasulyeli")),
    "somon": (("somon",), 400, 1100, ("füme", "wrap", "onigiri", "sushida", "mix", "bütün", "temizlenmemiş",
                                      "steak")),
    "hamsi": (("hamsi",), 400, 1100, ("marine", "soslu")),
    "mısır unu": (("mısır", "unu"), 200, 1100, ("organik", "glutensiz")),
    "çipura": (("çipura",), 900, 1100, ("fileto",)),
    "levrek": (("levrek",), 900, 1100, ("fileto",)),
    "karides": (("karides",), 400, 600, ("söğüş", "haşlanmış", "jumbo", "çim", "kuyruklu")),
    "mezgit": (("mezgit",), 400, 600, ("pane",)),
    "uskumru": (("uskumru",), 400, 600, ("füme", "konserve")),
    "limon": (("limon",), 900, 1100, ("aroma", "aromalı", "içecek", "maden", "suyu", "çiçeği", "tuzu", "kolonya",
                                      "domestos", "lipton", "fuse", "schweppes", "didi", "olips", "sos", "sosu")),
    "patlıcan": (("patlıcan",), 900, 1100, ("közlenmiş", "kızartma", "ezme", "salata", "salatası", "yoğurtlu",
                                            "kuru", "turşu")),
    "taze fasulye": (("taze", "fasulye"), 400, 1100, ("konserve",)),
    "ıspanak": (("ıspanak",), 400, 600, ("organik",)),
    "yeşil mercimek": (("yeşil", "mercimek"), 900, 1100, ("organik", "bio")),
    "nohut": (("nohut",), 900, 1100, ("haşlanmış", "organik", "leblebi", "unu", "çerez")),
    "haşlanmış nohut": (("haşlanmış", "nohut"), 350, 850, ()),
    "köftelik bulgur": (("köftelik", "bulgur"), 900, 1100, ("esmer", "çiğ")),
    "tahin": (("tahin",), 250, 700, ("organik", "pekmez", "helva", "helvası", "kakaolu", "esmer", "kabuklu")),
    "nar ekşisi": (("nar", "ekşisi"), 200, 400, ("organik",)),
    "irmik": (("irmik",), 400, 600, ("organik", "bebek", "baby", "helva", "helvası", "sütlü", "ballı")),
    "hindistan cevizi": (("hindistan", "cevizi"), 40, 200, ("sütü", "içeceği", "cipsi", "badem", "dondurma")),
    "bitter çikolata": (("bitter", ("çikolata", "çikolatası")), 90, 250, ("fındık", "fıstık", "fıstıklı",
                                                                            "dolgulu", "portakal", "damla", "pul",
                                                                            "kurabiye", "parça", "parçalı",
                                                                            "mini", "karam", "gece", "kremalı",
                                                                            "hoşbeş", "kek", "gofret", "bisküvi")),
    # Brownie 300 g ister: 200 g'lık kuvertür paketi 100 g'lık tabletten ucuza gelir.
    "bitter kuvertür": (("bitter", "kuvertür"), 150, 250, ()),
    "vegan çikolata": (("vegan", "çikolata"), 50, 300, ()),
    "çam fıstığı": (("çam", ("fıstık", "fıstığı")), 20, 200, ()),
    "antep fıstığı": (("antep", "fıstığı"), 50, 200, ("kabuklu", "dondurma", "cornetto", "çikolata", "vanilya",
                                                          "topu", "lokma", "kaplı")),
    "ceviz": (("ceviz",), 100, 200, ("incir", "granül", "granola", "ezmesi", "quark", "kabuklu")),
    "elma": (("elma",), 900, 1100, ("cips", "cipsi", "sirke", "sirkesi", "aroma", "aromalı", "granola", "nektar",
                                    "nektarı", "vitaminli", "suyu", "çıtır")),
    "beyaz peynir": (("beyaz", "peynir"), 200, 1000, ("otlu", "laktozsuz", "light", "keçi", "koyun", "süzme",
                                                      "olgunlaştırılmış", "çeçil", "tulum")),
    "közlenmiş biber": (("közlenmiş", "biber"), 400, 800, ()),
}
# Adetle satılanlar. Bunlarda etiket "ADET" olmalı; diğerlerinde olmamalı (çikolata yumurta 20 g ele).
COUNTED = {"yumurta", "yeşil soğan"}
# Başlıkta bu kelimeler varsa ürün çiğ malzeme değildir (konserve, hazır yemek). 15.10'da yanlış eşleşme bulundu.
EXCLUDE = ("haşlanmış", "hazır", "yemeği", "konserve", "salatası")
# Genel dışlamadan muaf tutulanlar: mısır markette yalnız konserve ya da haşlanmış satılır.
EXEMPT = {"mısır konservesi": ("haşlanmış", "konserve"), "haşlanmış nohut": ("haşlanmış",)}


def tr_lower(text):
    """Türkçe küçük harf: I -> ı, İ -> i (str.lower bunu yanlış yapar)."""
    return text.replace("I", "ı").replace("İ", "i").lower()


def pack_label(title, label):
    """Paket etiketi. Yumurtada kaynak etiket boş gelir: başlıktaki "10 Adet" kullanılır."""
    if label:
        return label
    m = re.search(r"(\d+)\s*adet\b", tr_lower(title))
    return f"{m.group(1)} ADET" if m else None


def grams(label):
    """Paket miktarı: gram, mililitre ya da adet. Tanınmazsa None."""
    m = re.match(r"([\d.,]+)\s*(KG|GR|G|LT|L|ML|ADET)\b", (label or "").upper())
    if not m:
        return None
    v = float(m.group(1).replace(",", "."))
    return v * 1000 if m.group(2) in ("KG", "LT", "L") else v


def accepts(keyword, title, label):
    """Ürün bu malzeme için uygun mu? Tüm zorunlu kelimeler var, dışlama kelimesi yok, paket aralıkta."""
    required, lo, hi, extra = INGREDIENTS[keyword]
    text = tr_lower(title)
    words = set(re.findall(r"\w+", text))
    resolved = pack_label(title, label) or ""
    if resolved.upper().endswith("ADET") != (keyword in COUNTED):
        return False
    g = grams(resolved)
    if g is None or not (lo <= g <= hi):
        return False
    excluded = tuple(w for w in EXCLUDE if w not in EXEMPT.get(keyword, ())) + extra
    if any(word in text for word in excluded):
        return False
    # "tereyağlı", "kuşbaşılı" gibi türevleri ele: zorunlu kelime tam kelime ya da "salça/salçası" olmalı
    for r in required:
        alternatives = r if isinstance(r, tuple) else (r,)
        if not any(w == a or (a == "salça" and w in ("salça", "salçası")) for a in alternatives for w in words):
            return False
    return True


def search(keyword):
    """İlk 3 sayfayı çeker (sayfa başına 25 ürün döner). Her istekten sonra 1 sn bekler."""
    products = []
    for page in range(3):
        body = json.dumps({"keywords": keyword, "pages": page, "size": 48, "latitude": LAT, "longitude": LON,
                           "distance": DIST}).encode()
        data = json.load(urllib.request.urlopen(urllib.request.Request(SOURCE, data=body, headers=HEADERS), timeout=20))
        time.sleep(1.0)
        content = data.get("content", [])
        products += content
        if len(content) < 25:
            break
    return products


def main(out_path, keywords):
    out = {"fetched_at": datetime.now().isoformat(timespec="seconds"), "source": SOURCE,
           "location": {"lat": LAT, "lon": LON, "distance_km": DIST}, "ingredients": {}}
    for kw in keywords:
        best = {}
        for p in search(kw):
            if not accepts(kw, p["title"], p.get("refinedVolumeOrWeight")):
                continue
            for d in p.get("productDepotInfoList", []):
                cur = best.get(d["marketAdi"])
                if cur is None or d["price"] < cur["price"]:
                    best[d["marketAdi"]] = {
                        "external_id": p["id"], "title": p["title"], "brand": p.get("brand"),
                        "pack_label": pack_label(p["title"], p.get("refinedVolumeOrWeight")),
                        "chain": d["marketAdi"], "depot": d["depotName"],
                        "price": d["price"], "unit_price": d.get("unitPrice"), "index_time": d["indexTime"],
                    }
        out["ingredients"][kw] = list(best.values())
        print(kw, {c: v["price"] for c, v in best.items()})
    json.dump(out, open(out_path, "w", encoding="utf-8"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:] or list(INGREDIENTS))
