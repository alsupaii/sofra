"""picks.json -> Flyway tohum göçü. Kullanım: python tools/make_seed.py <picks.json> <çıktı.sql> [taslak.sql]

Göç önce eski tohumu siler, sonra her şeyi yeniden yazar. Yeni fiyat günü = yeni göç dosyası (V5, V6...).
Fiyatlar marketfiyati.org.tr anlık görüntüsünden gelir. Her tarifin kaynağı source_url alanında; yapılış kendi
cümlelerimizledir.
Gram karşılıkları: docs/olculer.md (kaynak ve varsayımlar orada).
"""
import json
import sys
from datetime import datetime
from urllib.parse import urlparse

SRC, DST = sys.argv[1], sys.argv[2]
data = json.load(open(SRC, encoding="utf-8"))

CHAINS = {"migros": "Migros", "a101": "A101", "bim": "BİM", "carrefour": "CarrefourSA", "hakmar": "Hakmar",
          "sok": "ŞOK", "tarim_kredi": "Tarım Kredi"}
# arama kelimesi -> malzeme adı (alınacak malzemeler)
KEYWORD_TO_INGREDIENT = {"kuru fasulye": "Kuru fasulye", "kuru soğan": "Soğan", "dana kuşbaşı": "Dana kuşbaşı",
                         "tereyağı": "Tereyağı", "biber salçası": "Biber salçası", "domates salçası": "Domates salçası",
                         "süt": "Süt", "domates": "Domates", "patates": "Patates", "havuç": "Havuç",
                         "sivri biber": "Sivri biber", "yumurta": "Yumurta", "kırmızı mercimek": "Kırmızı mercimek",
                         "pirinç": "Pirinç", "arpa şehriye": "Arpa şehriye",
                         # 16.10 (2): tavuk sote, sütlaç, pizza, ramen
                         "tavuk göğüs": "Tavuk göğsü", "kapya biber": "Kapya biber", "toz şeker": "Toz şeker",
                         "buğday nişastası": "Buğday nişastası", "un": "Un", "maya": "Kuru maya",
                         "rendelenmiş domates": "Domates sos", "domates püresi": "Domates sos",
                         "kaşar peyniri": "Kaşar peyniri",
                         "mozarella": "Mozzarella", "sucuk": "Sucuk", "mısır konservesi": "Mısır konservesi",
                         "dilimli zeytin": "Dilimli zeytin", "sarımsak": "Sarımsak", "noodle": "Noodle",
                         "soya sosu": "Soya sosu", "zencefil": "Zencefil", "yeşil soğan": "Taze soğan",
                         "susam yağı": "Susam yağı", "soya filizi": "Soya filizi",
                         # 16.10 (3): Samet'in fotoğraf verdiği yemekler
                         "kültür mantarı": "Kültür mantarı", "kavurma": "Kavurma", "krema": "Krema",
                         "esmer şeker": "Esmer şeker", "pirzola": "Tavuk but", "but ızgara": "Tavuk but",
                         "mor soğan": "Mor soğan", "kabak": "Kabak"}
# evde olması beklenen temel malzemeler (hiçbir tarifte fiyatlanmaz)
STAPLES = ["Sıvı yağ", "Zeytinyağı", "Tuz", "Kimyon", "Karabiber", "Toz kırmızı biber", "Kuru kırmızı biber", "Su",
           "Pul biber", "Et suyu tableti", "Limon suyu", "Kuru nane", "Tarçın", "Kekik", "Fesleğen", "Kabartma tozu",
           "Susam", "Tavuk baharatı", "Sirke"]
# Un ve şeker temel değil: pizzada 600 g un, sütlaçta 180 g şeker alınır. Küçük miktar (1 kaşık) satırda 0 yazılır,
# o tarifte evde var sayılır (RecipeLine.atHome).

# Gram karşılıkları (docs/olculer.md). Bardak: yemek.com/bardak-olculeri. Adet ağırlıkları varsayım.
SU_BARDAGI = {"Kuru fasulye": 190, "Kırmızı mercimek": 170, "Pirinç": 160, "Süt": 200}
YEMEK_KASIGI = 15      # tereyağı, salça (1 su bardağı ~ 15 yemek kaşığı)
KAHVE_FINCANI_SEHRIYE = 55
ADET = {"Soğan orta": 120, "Soğan büyük": 200, "Havuç": 80, "Patates büyük": 250, "Domates orta": 150, "Sivri biber": 20,
        "Kapya biber": 150}
# 16.10 (2) dönüşümleri. Un: yemek.com/bardak-olculeri. Şeker 180 g ve pirinç 40 g: tarifin kendi sayfası.
# Diğerleri varsayım (docs/olculer.md).
SU_BARDAGI["Un"] = 120
SEKER_SU_BARDAGI = 180
NISASTA_YK_TEPELEME = 15
SIVI_YK = 15            # soya sosu, susam yağı: 1 yemek kaşığı ~ 15 ml
MISIR_YK = 15
KASAR_RENDE_SU_BARDAGI = 100
MOZZARELLA_RENDE_CAY_BARDAGI = 50
DOMATES_SOS_SU_BARDAGI = 200
KURU_MAYA_PAKET = 10
NOODLE_PAKET = 70
SARIMSAK_DIS = 5
ZENCEFIL_TATLI_KASIGI = 5
TAZE_SOGAN_DEMET_DAL = 8   # 1 demet en az 8 dal kabul edildi
# 16.10 (3) dönüşümleri, hepsi varsayım (docs/olculer.md).
ADET.update({"Domates büyük": 200, "Mor soğan orta": 120, "Mor soğan küçük": 80, "Kabak": 200})
MAYA_TATLI_KASIGI = 3
MAYA_CAY_KASIGI = 2
MANTAR_KASE = 100          # yemek.com vejetaryen pizzada "100 g kültür mantarı" ile aynı kabul
KASE_RENDE = 100           # 1 kase rendelenmiş peynir = 1 su bardağı
MISIR_KUTU = 340           # raftaki yaygın kutu
TAVUK_GOGUS_DILIM = 150
ESMER_SEKER_CEYREK_BARDAK = 55   # 1/4 ABD bardağı (60 ml), bastırılmış esmer şeker

# Tartıyla satılan dökme sebze: markasız, "1 KG" etiketli. Fiyatı kilo fiyatı; uygulama kullanılan gramı fiyatlar (V6).
LOOSE = {"Soğan", "Domates", "Patates", "Havuç", "Sivri biber", "Kapya biber", "Sarımsak", "Mor soğan", "Kabak"}

COMMONS = "https://commons.wikimedia.org/wiki/File:"
# Samet'in verdiği fotoğraf: kaynak ve lisans satırı yazılmaz (Görseller sayfası "Samet seçti" yazar).
SAMET = ("Samet", "", "")

RECIPES = [
    {
        "slug": "etli-kuru-fasulye", "title": "Etli kuru fasulye", "cook_minutes": 80, "servings": 6,
        "steps": [
            "Fasulyeyi bir gece önceden suda beklet.",
            "Suyunu süz, fasulyeyi yıka. Yeni suda haşla, suyunu at.",
            "Eti ayrı tencerede haşla. Suyunu sakla, eti ayır.",
            "Tereyağı ile sıvı yağı ısıt, doğranmış soğanı kavur.",
            "Haşlanmış eti ekle, kısaca kavur.",
            "Salçayı ekle, kokusu çıkana kadar kavur. Fasulyeyi ekle, karıştır.",
            "Tuz, kimyon ve karabiberi ekle. Sıcak su ya da sakladığın et suyuyla üstünü kapat.",
            "Kısık ateşte fasulye yumuşayana kadar pişir.",
        ],
        "source_url": "https://www.yemek.com/tarif/etli-kuru-fasulye/",
        "photo": SAMET,  # 16.10: Commons fotoğrafı yerine Samet'in seçtiği
        # (malzeme, sayı, birim, kullanılan miktar g/ml/adet; temel malzemede 0)
        "lines": [
            ("Kuru fasulye", 2, "su bardağı", 2 * SU_BARDAGI["Kuru fasulye"]),
            ("Soğan", 2, "adet orta boy", 2 * ADET["Soğan orta"]),
            ("Dana kuşbaşı", 300, "g", 300),
            ("Tereyağı", 1, "yemek kaşığı", 1 * YEMEK_KASIGI),
            ("Biber salçası", 2, "yemek kaşığı", 2 * YEMEK_KASIGI),
            ("Sıvı yağ", 2, "yemek kaşığı", 0),
            ("Tuz", 1, "çay kaşığı", 0),
            ("Kimyon", 1, "çay kaşığı", 0),
            ("Karabiber", 1, "çay kaşığı", 0),
        ],
    },
    {
        "slug": "etsiz-kuru-fasulye", "title": "Etsiz kuru fasulye", "cook_minutes": 120, "servings": 6,
        "steps": [
            "Fasulyeyi bir gece önceden su ve sütle buzdolabında beklet.",
            "Suyunu süz, fasulyeyi yavaşça yıka.",
            "Fasulyeyi tuzlu suda haşla, köpüğünü al. Birkaç tane tadıp piştiğini kontrol et, süz.",
            "Soğanı ince doğra. Tereyağı ve zeytinyağında yumuşat.",
            "Toz kırmızı biberi ve salçayı ekle. Su ya da et suyunu ve tuzu ekle, kısa süre kaynat.",
            "Fasulyeyi ve kuru biberleri sosa ekle. Kaşıkla karıştırma, tencereyi salla.",
            "Sos koyulaşıp üstte yağ toplanana kadar kısık ateşte yaklaşık 20 dakika pişir.",
            "Mümkünse bir gece dinlendir. Isıtırken kaşıkla karıştırma.",
        ],
        "source_url": "https://yemek.com/tarif/etsiz-kuru-fasulye/",
        "photo": SAMET,  # 16.10: Commons fotoğrafı yerine Samet'in seçtiği
        "lines": [
            ("Kuru fasulye", 2, "su bardağı", 2 * SU_BARDAGI["Kuru fasulye"]),
            ("Süt", 1, "su bardağı", 1 * SU_BARDAGI["Süt"]),
            ("Tereyağı", 5, "yemek kaşığı", 5 * YEMEK_KASIGI),
            ("Soğan", 2, "adet orta boy", 2 * ADET["Soğan orta"]),
            ("Domates salçası", 1, "yemek kaşığı", 1 * YEMEK_KASIGI),
            ("Zeytinyağı", 4, "yemek kaşığı", 0),
            ("Tuz", 4, "çay kaşığı", 0),
            ("Toz kırmızı biber", 1, "tatlı kaşığı", 0),
            ("Kuru kırmızı biber", 3, "adet", 0),
            ("Su", 2.5, "su bardağı", 0),
        ],
    },
    {
        "slug": "mercimek-corbasi", "title": "Mercimek çorbası", "cook_minutes": 60, "servings": 6,
        "steps": [
            "Derin tencerede sıvı yağı ısıt. Doğranmış soğanı yumuşayana kadar kavur.",
            "Unu ekle, kokusu çıkıp renk alana kadar kavur. Havucu ve patatesi ekle, karıştır.",
            "Yıkayıp süzdüğün mercimeği, tuzu ve karabiberi ekle. İyice karıştır.",
            "Et suyu tabletiyle hazırladığın sıcak suyu ekle.",
            "Kapağı kapalı, ara ara karıştırarak yaklaşık 40 dakika pişir. Sebzeler iyice yumuşamalı.",
            "El blenderıyla pürüzsüz olana kadar çek. 5 dakika daha kaynat, ocaktan al.",
            "Küçük tavada sıvı yağı ve tereyağını ısıt. Pul biberi ekle, 2 dakika sonra ocaktan al.",
            "Çorbayı kaselere koy, üstüne biberli yağı gezdir. Sıcak servis et.",
        ],
        "source_url": "https://yemek.com/tarif/mercimek-corbasi/",
        "photo": SAMET,  # 16.10: Commons fotoğrafı yerine Samet'in seçtiği
        "lines": [
            ("Kırmızı mercimek", 1.5, "su bardağı", 1.5 * SU_BARDAGI["Kırmızı mercimek"]),
            ("Soğan", 1, "adet büyük", ADET["Soğan büyük"]),
            ("Havuç", 1, "adet", ADET["Havuç"]),
            ("Patates", 1, "adet büyük", ADET["Patates büyük"]),
            ("Tereyağı", 2, "yemek kaşığı", 2 * YEMEK_KASIGI),
            ("Sıvı yağ", 6, "yemek kaşığı", 0),
            ("Un", 1, "yemek kaşığı", 0),
            ("Tuz", 1, "çay kaşığı", 0),
            ("Karabiber", 1, "çay kaşığı", 0),
            ("Pul biber", 1, "çay kaşığı", 0),
            ("Et suyu tableti", 1, "adet", 0),
            ("Su", 6, "su bardağı", 0),
        ],
    },
    {
        "slug": "menemen", "title": "Menemen", "cook_minutes": 40, "servings": 4,
        "steps": [
            "Geniş tavada zeytinyağını ve tereyağını ısıt.",
            "Doğradığın sivri biberleri ekle, kavur.",
            "Rendelediğin domatesleri biberlerin üstüne ekle.",
            "Tuz, karabiber ve pul biberi ekle. Domatesin suyu azalana kadar pişir.",
            "Suyu biraz çekilince yumurta aklarını ekle, sürekli karıştır.",
            "Aklar pişince sarıları ekle. 1 dakika karıştır, ocaktan al.",
            "İstersen doğranmış maydanoz serp. Sıcak servis et.",
        ],
        "source_url": "https://yemek.com/tarif/menemen/",
        "photo": SAMET,  # 16.10: Commons fotoğrafı yerine Samet'in seçtiği
        "lines": [
            ("Domates", 3, "adet orta boy", 3 * ADET["Domates orta"]),
            ("Sivri biber", 4, "adet", 4 * ADET["Sivri biber"]),
            ("Yumurta", 3, "adet", 3),
            ("Tereyağı", 2, "yemek kaşığı", 2 * YEMEK_KASIGI),
            ("Zeytinyağı", 2, "yemek kaşığı", 0),
            ("Tuz", 1, "çay kaşığı", 0),
            ("Karabiber", 0.5, "çay kaşığı", 0),
            ("Pul biber", 0.5, "çay kaşığı", 0),
        ],
    },
    {
        "slug": "sehriyeli-pirinc-pilavi", "title": "Şehriyeli pirinç pilavı", "cook_minutes": 30, "servings": 4,
        "steps": [
            "Pirinci sıcak suyla kapla, yaklaşık 15 dakika beklet. Nişastası çıksın.",
            "Bu sırada tencerede sıvı yağı ve tereyağını erit. Şehriyeyi ekle, orta-kısık ateşte kavur.",
            "Pirincin suyunu süz. Pirinci tencereye al, kavurmaya devam et.",
            "Sıcak suyu ve limon suyunu ekle, pişir.",
            "Ocaktan al. Kapağı kapalı 10 dakika demlendir.",
        ],
        "source_url": "https://yemek.com/tarif/sehriyeli-pirinc-pilavi/",
        "photo": SAMET,  # 16.10: Commons fotoğrafı yerine Samet'in seçtiği
        "lines": [
            ("Pirinç", 2, "su bardağı", 2 * SU_BARDAGI["Pirinç"]),
            ("Arpa şehriye", 1, "kahve fincanı", KAHVE_FINCANI_SEHRIYE),
            ("Tereyağı", 2, "yemek kaşığı", 2 * YEMEK_KASIGI),
            ("Sıvı yağ", 1, "yemek kaşığı", 0),
            ("Tuz", 2, "çay kaşığı", 0),
            ("Limon suyu", 3, "damla", 0),
            ("Su", 2.5, "su bardağı", 0),
        ],
    },
    # 16.10 (3): fotoğraflarını Samet verdi (gelen-foto/). Tarif fotoğrafa uyan kaynaktan alındı.
    {
        "slug": "tavuk-sote", "title": "Tavuk sote", "cook_minutes": 30, "servings": 4,
        "steps": [
            "Geniş bir tavayı orta-yüksek ateşte ısıt, 1 kaşık zeytinyağı ekle.",
            "Küçük doğradığın tavuğu hafif kızarana kadar sotele, tabağa al. Tava kalabalıksa iki seferde yap.",
            "Kalan zeytinyağını ekle. Dilimlenmiş mantarı, doğranmış sarımsağı ve soğanı sotele.",
            "Kapya ve sivri biberi ekle, birkaç dakika sotele. Salçaları ekle, karıştır.",
            "Doğranmış domatesi, tavuğu, toz kırmızı biberi, tuzu, kekiği, karabiberi ve suyu ekle, karıştır.",
            "Kapağı kapat. Orta ateşte 10 dakika, tavuk iyice pişene kadar pişir.",
        ],
        "source_url": "https://cookingorgeous.com/blog/tavuk-sote-turkish-chicken-saute/",
        "photo": SAMET,
        "lines": [
            ("Tavuk göğsü", 700, "g", 700),               # tarifte "göğüs ya da but"
            ("Kültür mantarı", 200, "g", 200),
            ("Sarımsak", 3, "diş", 3 * SARIMSAK_DIS),     # tarifte 2-3 diş
            ("Soğan", 1, "adet orta boy", ADET["Soğan orta"]),  # tarifte isteğe bağlı
            ("Kapya biber", 100, "g", 100),               # tarifte "kırmızı Romano biberi"
            ("Sivri biber", 100, "g", 100),               # tarifte "Türk yeşil biberi"
            ("Domates", 250, "g", 250),
            ("Domates salçası", 1, "yemek kaşığı", 0),
            ("Biber salçası", 1, "yemek kaşığı", 0),      # tarifte isteğe bağlı
            ("Zeytinyağı", 2, "yemek kaşığı", 0),
            ("Toz kırmızı biber", 1, "tatlı kaşığı", 0),
            ("Tuz", 1, "tatlı kaşığı", 0),
            ("Kekik", 1, "tatlı kaşığı", 0),
            ("Karabiber", 0.5, "tatlı kaşığı", 0),
            ("Su", 50, "ml", 0),
        ],
    },
    {
        "slug": "firin-sutlac", "title": "Fırın sütlaç", "cook_minutes": 100, "servings": 10,
        "steps": [
            "2 litre sütü ve pirinci derin bir tencereye al.",
            "Kaynayınca ateşi kısık-orta ayara al.",
            "Ara ara karıştırarak 1-1,5 saat pişir. Süt azalsın, pirinç tam pişsin. Dibini tutturma, taşırma.",
            "Nişastayı 2 kaşık sütle pürüzsüz olana kadar karıştır. Tencereye ekle, sürekli karıştırarak 2-3 dakika "
            "pişir.",
            "Şekeri, tuzu ve kremayı ekle. Sürekli karıştırarak 5 dakika pişir. Hafif koyulaşsın ama akışkan kalsın. "
            "Ocağı kapat.",
            "Fırına dayanıklı kaselere paylaştır. Her kaseden önce tencereyi karıştır, pirinç eşit dağılsın.",
            "Fırını yalnız üst ızgara ayarına getir.",
            "Kaseleri derin bir tepsiye diz. Kaselerin yarısına kadar kaynar su dök. Tepsiyi orta rafa koy, üstleri "
            "kızarana kadar pişir.",
            "Oda sıcaklığına gelince buzdolabında soğut. İstersen üstüne dövülmüş fındık ya da tarçın serp.",
        ],
        "source_url": "https://www.chocolatesandchai.com/sutlac-turkish-rice-pudding-recipe/",
        "photo": SAMET,
        "lines": [
            ("Süt", 2, "litre", 2030),                  # + 2 yemek kaşığı nişasta için
            ("Pirinç", 75, "g", 75),                    # tarifte kısa taneli beyaz pirinç
            ("Buğday nişastası", 25, "g", 25),
            ("Toz şeker", 200, "g", 200),
            ("Krema", 120, "ml", 120),
            ("Tuz", 1, "tutam", 0),
            ("Tarçın", 1, "tatlı kaşığı", 0),           # isteğe bağlı, üstüne
        ],
    },
    {
        "slug": "zencefilli-soya-soslu-tavuk", "title": "Zencefilli soya soslu tavuk", "cook_minutes": 60,
        "servings": 8,
        "steps": [
            "Sarımsağı ince doğra, zencefili rendele. Küçük bir kasede esmer şekeri, soya sosunu, sarımsağı, "
            "zencefili, karabiberi ve 1 kaşık sıvı yağı karıştır.",
            "Tavukları geniş bir kaba ya da kilitli poşete koy. Sosu üstüne dök, her yeri kaplansın. En az 30 dakika, "
            "en çok 1 gün buzdolabında beklet.",
            "Geniş bir tavayı orta ateşte ısıt. Yarım kaşık sıvı yağ ekle, tavaya yay.",
            "Tavukların yarısını iki yüzü iyice kızarıp içi pişene kadar pişir. Temiz bir tabağa al, kalanını da pişir.",
            "Kalan sosu tavaya dök. Dipteki kızarmış parçaları çırparak kaynat. Koyu bir sos olana kadar kaynat.",
            "Ocağı kapat. Tavukları tavaya geri koy, sosa bula. İstersen doğranmış taze soğan ve susam serp.",
        ],
        "source_url": "https://www.budgetbytes.com/sticky-ginger-soy-glazed-chicken/",
        "photo": SAMET,
        "lines": [
            ("Tavuk but", 8, "adet kemiksiz", 800),     # tarifte 1,75 lb (~800 g) derisiz but
            ("Esmer şeker", 4, "yemek kaşığı", ESMER_SEKER_CEYREK_BARDAK),  # tarifte 1/4 cup
            ("Soya sosu", 3, "yemek kaşığı", 3 * SIVI_YK),
            ("Sarımsak", 2, "diş", 2 * SARIMSAK_DIS),
            ("Zencefil", 1, "yemek kaşığı", 2 * ZENCEFIL_TATLI_KASIGI),  # taze, rendelenmiş
            ("Taze soğan", 2, "dal", 0),   # isteğe bağlı süs; yalnız Hakmar'da var, evde var sayılır
            ("Sıvı yağ", 1.5, "yemek kaşığı", 0),
            ("Karabiber", 1, "çay kaşığı", 0),
            ("Susam", 1, "tatlı kaşığı", 0),             # isteğe bağlı, üstüne
        ],
    },
    {
        # Tarif 2 pizza çıkarır; sayfada 4 kişilik.
        "slug": "kavurmali-pizza", "title": "Kavurmalı pizza", "cook_minutes": 60, "servings": 4,
        "steps": [
            "Unu geniş bir kaba al. Ortasını aç, mayayı koy. Şekeri ve tuzu ekle.",
            "Ilık suyun hepsini ekle.",
            "Zeytinyağını ekle, malzemeler birleşene kadar yoğur.",
            "Kabın üstünü streç filmle ört. Oda sıcaklığında yaklaşık 30 dakika, hacmi iki katına çıkana kadar "
            "dinlendir.",
            "Hamuru biraz yoğurup havasını al, ikiye böl. Bu hamurdan 2 pizza çıkar.",
            "Hamuru pişirme kâğıdı serili tepsiye al. Elinle ortadan kenarlara doğru yuvarlak aç. İstersen oklava kullan.",
            "Salçayı, açacak kadar suyu ve kekiği bir kasede karıştır. Sosu hamurun her yerine sür, rendelenmiş "
            "kaşarı serp.",
            "Küp doğranmış domatesi, kavurmayı ve biberi diz. 180 derecede ısıtılmış fırında altı ve üstü kızarana "
            "kadar pişir.",
            "Sıcak servis et. İstersen üstüne biraz zeytinyağı gezdir.",
        ],
        "source_url": "https://yemek.com/tarif/kavurmali-pizza/",
        "photo": SAMET,
        "lines": [
            ("Un", 5, "su bardağı", 5 * SU_BARDAGI["Un"]),
            ("Kuru maya", 0.5, "paket", KURU_MAYA_PAKET / 2),
            ("Kavurma", 200, "g", 200),
            ("Kaşar peyniri", 150, "g", 150),
            ("Domates", 1, "adet orta boy", ADET["Domates orta"]),
            ("Sivri biber", 1, "adet", ADET["Sivri biber"]),
            ("Domates salçası", 1, "yemek kaşığı", 0),
            ("Toz şeker", 1, "yemek kaşığı", 0),
            ("Zeytinyağı", 4, "yemek kaşığı", 0),
            ("Su", 2, "su bardağı", 0),
            ("Tuz", 1, "tatlı kaşığı", 0),
            ("Kekik", 1, "tatlı kaşığı", 0),
        ],
    },
    {
        # Tarif 2 pizza çıkarır; 4 kişilik kabul edildi (varsayım, docs/olculer.md).
        "slug": "sucuklu-pizza", "title": "Sucuklu pizza", "cook_minutes": 52, "servings": 4,
        "steps": [
            "Ilık suyu, şekeri ve mayayı bir kapta karıştır.",
            "Zeytinyağının 3 kaşığını, unu ve tuzu ekleyip yoğur. Hamur toplanmazsa unu azar azar ekle. Hamur çok "
            "sert olmasın.",
            "Üstünü kapat, 30 dakika mayalandır.",
            "Bu sırada rendelenmiş domatesi, sarımsağı, bir tutam tuzu ve kalan zeytinyağını tencerede pişir, "
            "soğumaya bırak. Sucuğu ince dilimle, kaşarı rendele.",
            "Mayalanan hamuru ikiye böl. Unlu tezgâhta yuvarlak aç, kenarlarını içe kıvır.",
            "Sosu hamurun üstüne sür.",
            "Kaşarı eşit serp, sucuk dilimlerini diz.",
            "En yüksek ayara (220-250 derece) ısıtılmış fırında yaklaşık 10 dakika pişir. Dilimleyip servis et.",
        ],
        "source_url": "https://yemek.com/tarif/sucuklu-pizza/",
        "photo": SAMET,
        "lines": [
            ("Un", 3, "su bardağı", 3 * SU_BARDAGI["Un"]),
            ("Kuru maya", 1, "tatlı kaşığı", MAYA_TATLI_KASIGI),
            ("Sucuk", 200, "g", 200),
            ("Kaşar peyniri", 250, "g", 250),             # tarifte "isteğe göre mozzarella"
            ("Domates", 2, "adet büyük boy", 2 * ADET["Domates büyük"]),  # rendelenmiş
            ("Sarımsak", 2, "diş", 2 * SARIMSAK_DIS),
            ("Toz şeker", 1, "tatlı kaşığı", 0),
            ("Zeytinyağı", 4, "yemek kaşığı", 0),         # 3 hamura, 1 sosa
            ("Su", 1.5, "su bardağı", 0),
            ("Tuz", 1, "tatlı kaşığı", 0),
        ],
    },
    {
        "slug": "tavuklu-pizza", "title": "Tavuklu pizza", "cook_minutes": 45, "servings": 4,
        "steps": [
            "Unu, mayayı ve tuzu yoğurma kabında karıştır. Ilık suyu ve 1 kaşık zeytinyağını ekle. Ele yapışmayan "
            "yumuşak bir hamur olana kadar yoğur. Üstünü ört, ılık yerde 30-40 dakika mayalandır.",
            "Tavuk göğsünü jülyen ya da küp doğra, tavuk baharatıyla karıştır. Sıvı yağda suyunu salıp çekene kadar "
            "sotele.",
            "Domates sosunu, kalan zeytinyağını, fesleğeni, pul biberi, toz kırmızı biberi, karabiberi ve tuzu bir "
            "kasede karıştır.",
            "Mor soğanı ince doğra, biberleri ince dilimle. Mısırın suyunu süz.",
            "Mayalanan hamuru elinle ya da merdaneyle pizza şeklinde aç. Pişirme kâğıdı serili tepsiye al.",
            "Sosu hamura eşit yay.",
            "Tavuğu, soğanı, biberleri ve mısırı sosun üstüne dağıt.",
            "En üste bol rendelenmiş mozzarella serp.",
            "200 derecede ısıtılmış fırında kenarları ve üstü kızarana kadar, yaklaşık 15-20 dakika pişir.",
        ],
        "source_url": "https://yemek.com/tarif/tavuklu-pizza/",
        "photo": SAMET,
        "lines": [
            ("Un", 300, "g", 300),
            ("Kuru maya", 2, "çay kaşığı", 2 * MAYA_CAY_KASIGI),
            ("Tavuk göğsü", 2, "dilim", 2 * TAVUK_GOGUS_DILIM),
            ("Domates sos", 250, "ml", 250),
            ("Mozzarella", 1, "kase", KASE_RENDE),       # rendelenmiş; tarifte "ya da kaşar"
            ("Mor soğan", 1, "adet küçük boy", ADET["Mor soğan küçük"]),
            ("Kapya biber", 1, "adet", ADET["Kapya biber"]),  # tarifte "kırmızı biber"
            ("Sivri biber", 1, "adet", ADET["Sivri biber"]),
            ("Mısır konservesi", 1, "kutu", MISIR_KUTU),
            ("Zeytinyağı", 2, "yemek kaşığı", 0),        # 1 hamura, 1 sosa
            ("Sıvı yağ", 1, "yemek kaşığı", 0),
            ("Tavuk baharatı", 1, "yemek kaşığı", 0),
            ("Su", 1, "su bardağı", 0),
            ("Fesleğen", 2, "çay kaşığı", 0),
            ("Pul biber", 1, "çay kaşığı", 0),
            ("Toz kırmızı biber", 1, "çay kaşığı", 0),
            ("Karabiber", 1, "çay kaşığı", 0),
            ("Tuz", 2, "çay kaşığı", 0),                 # 1 hamura, 1 sosa
        ],
    },
    {
        # Tarif 2 orta boy pizza çıkarır; 4 kişilik kabul edildi (varsayım, docs/olculer.md).
        "slug": "sebzeli-pizza", "title": "Sebzeli pizza", "cook_minutes": 40, "servings": 4,
        "steps": [
            "Sütü, suyu, mayayı ve şekeri yoğurma kabında karıştır, maya erisin.",
            "Unu ve tuzu ekleyip yoğur. Unu azar azar ekle. Elini yağlayarak hamuru topla.",
            "Orta yumuşaklıkta bir hamur olsun. Üstünü ört, 30-40 dakika mayalandır.",
            "Rendelenmiş domatesi, sarımsağı ve zeytinyağını tavaya al, pişir.",
            "Salçayı, bir küp şekeri, sirkeyi, baharatları ve bir tutam tuzu ekle. 5 dakika daha pişir, soğumaya bırak.",
            "Mayalanan hamuru yeniden yoğur. Unlu tezgâhta 2 eşit parçaya böl, top yap.",
            "Elinle ya da oklavayla yuvarlak aç. Yağlamadan doğrudan fırın tepsisine al.",
            "Hamur tepsiye tutunup biraz kabarsın, sonra sosu yay.",
            "Önce biraz kaşar serp. Dilimlenmiş mantarı, kabağı, biberi, mısırı ve halka doğranmış mor soğanı diz. "
            "Susam serp.",
            "200 derecede, alt-üst ısıtmada 10-15 dakika pişir. Kalan kaşarı serp.",
            "2-3 dakika daha pişir, sıcak servis et.",
        ],
        "source_url": "https://yemek.com/tarif/sebzeli-pizza/",
        "photo": SAMET,
        "lines": [
            ("Un", 3, "su bardağı", 3 * SU_BARDAGI["Un"]),  # tarifte 2,5-3
            ("Süt", 0.5, "su bardağı", SU_BARDAGI["Süt"] / 2),
            ("Kuru maya", 0.5, "paket", KURU_MAYA_PAKET / 2),
            ("Kaşar peyniri", 2, "su bardağı", 2 * KASAR_RENDE_SU_BARDAGI),  # rendelenmiş
            ("Kültür mantarı", 1, "kase", MANTAR_KASE),
            ("Kabak", 1, "adet", ADET["Kabak"]),
            ("Sivri biber", 2, "adet", 2 * ADET["Sivri biber"]),  # tarifte "yeşil köy biberi"
            ("Mısır konservesi", 4, "yemek kaşığı", 4 * MISIR_YK),
            ("Mor soğan", 1, "adet orta boy", ADET["Mor soğan orta"]),
            ("Domates", 1, "adet orta boy", ADET["Domates orta"]),  # rendelenmiş, sosa
            ("Sarımsak", 1, "diş", SARIMSAK_DIS),
            ("Domates salçası", 1, "tatlı kaşığı", 0),
            ("Toz şeker", 1, "tatlı kaşığı", 0),          # + 1 küp sosa
            ("Su", 1, "su bardağı", 0),
            ("Sıvı yağ", 3, "yemek kaşığı", 0),
            ("Zeytinyağı", 1, "yemek kaşığı", 0),
            ("Tuz", 1, "çay kaşığı", 0),
            ("Sirke", 2, "damla", 0),
            ("Toz kırmızı biber", 1, "tutam", 0),
            ("Fesleğen", 1, "tutam", 0),
            ("Kekik", 1, "tutam", 0),
            ("Susam", 1, "yemek kaşığı", 0),
        ],
    },
    {
        "slug": "ramen", "title": "Ramen", "cook_minutes": 45, "servings": 2,
        "steps": [
            "Tavuğu üstünü örtecek kadar suyla tencerede haşla. Zencefili, tuzu, sarımsağı ve taze soğanın "
            "yarısını ekle.",
            "Pişen tavuğu çıkar, didikle. Kalan suyu süz.",
            "Süzdüğün suya soya sosunu ve susam yağını ekle, yeniden kaynat.",
            "Yumurtaları kaynar suda 6-7 dakika haşla.",
            "Ayrı tencerede suya kabartma tozunu ekle. Erişteyi paketteki süreye göre pişir (genelde 4-5 dakika).",
            "Derin kaseye önce erişteyi koy. Üstüne tavuğu, ikiye böldüğün yumurtayı, taze soğanın yeşil "
            "kısmını ve soya filizini diz.",
            "Sıcak çorba suyunu gezdir. İstersen biraz daha susam yağı ya da acı sos ekle.",
        ],
        "source_url": "https://yemek.com/tarif/ramen/",
        "photo": SAMET,
        "lines": [
            ("Tavuk göğsü", 400, "g", 400),  # tarifte "tavuk"
            ("Noodle", 1, "paket", NOODLE_PAKET),  # tarifte "1 paket ramen (noodle da olur)"
            ("Yumurta", 2, "adet", 2),
            ("Taze soğan", 8, "dal", 8 / TAZE_SOGAN_DEMET_DAL),  # tarifte 4-5 dal + 4-5 dal; demetle satılır
            ("Soya filizi", 100, "g", 100),
            ("Soya sosu", 2, "yemek kaşığı", 2 * SIVI_YK),
            ("Susam yağı", 1, "yemek kaşığı", SIVI_YK),
            ("Zencefil", 1, "tatlı kaşığı", ZENCEFIL_TATLI_KASIGI),  # taze, rendelenmiş
            ("Sarımsak", 2, "diş", 2 * SARIMSAK_DIS),
            ("Kabartma tozu", 0.5, "çay kaşığı", 0),
            ("Tuz", 1, "çay kaşığı", 0),
        ],
    },
]


def q(text):
    return "'" + text.replace("\\", "\\\\").replace("'", "''") + "'"


def kurus(price):
    return round(price * 100)


def timestamp(text):
    return datetime.strptime(text, "%d.%m.%Y %H:%M").strftime("%Y-%m-%d %H:%M:00")


picks = []
for keyword, ingredient in KEYWORD_TO_INGREDIENT.items():
    for item in data["ingredients"][keyword]:
        picks.append((ingredient, item))

used_chains = sorted({item["chain"] for _, item in picks})
out = [f"-- Üretildi: tools/make_seed.py. Kaynak: {SRC} (marketfiyati.org.tr, {data['fetched_at']}).",
       "-- Önce eski tohum silinir (yabancı anahtar sırasıyla), sonra hepsi yeniden yazılır.", ""]
for table in ("recipe_ingredient", "recipe", "price_snapshot", "ingredient_product", "product", "ingredient",
              "store_chain"):
    out.append(f"DELETE FROM {table};")
out.append("")

out.append("INSERT INTO store_chain (code, name) VALUES")
out.append(",\n".join(f"  ({q(c)}, {q(CHAINS[c])})" for c in used_chains) + ";")
out.append("")

out.append("INSERT INTO ingredient (name, is_staple) VALUES")
rows = [f"  ({q(i)}, FALSE)" for i in dict.fromkeys(KEYWORD_TO_INGREDIENT.values())] + [f"  ({q(s)}, TRUE)" for s in STAPLES]
out.append(",\n".join(rows) + ";")
out.append("")

seen, loose = {}, set()
for ingredient, item in picks:
    seen.setdefault(item["external_id"], item)
    if ingredient in LOOSE and item.get("brand") == "Markasız" and item["pack_label"] == "1 KG":
        loose.add(item["external_id"])
out.append("INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES")
out.append(",\n".join(
    f"  ({q(i['external_id'])}, {q(i['title'])}, {q(i['brand']) if i.get('brand') else 'NULL'}, {q(i['pack_label'])}, "
    f"{'TRUE' if i['external_id'] in loose else 'FALSE'})"
    for i in seen.values()) + ";")
out.append("")

linked = set()
for ingredient, item in picks:
    pair = (ingredient, item["external_id"])
    if pair in linked:  # aynı ürün birden çok zincirde satılırsa tek bağlantı
        continue
    linked.add(pair)
    out.append("INSERT INTO ingredient_product (ingredient_id, product_id) "
               f"SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = {q(ingredient)} "
               f"AND p.external_id = {q(item['external_id'])};")
out.append("")

for _, item in picks:
    out.append("INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) "
               f"SELECT p.id, c.id, {q(item['depot'])}, {kurus(item['price'])}, "
               f"{q(item['unit_price']) if item.get('unit_price') else 'NULL'}, {q(timestamp(item['index_time']))} "
               f"FROM product p, store_chain c WHERE p.external_id = {q(item['external_id'])} AND c.code = {q(item['chain'])};")
out.append("")

known = set(KEYWORD_TO_INGREDIENT.values()) | set(STAPLES)
drafts = ["-- Fotoğrafı gelmemiş tarifler. GÖÇE KOYMA: fotoğraf kolonları yer tutucu.",
          "-- Yalnız önizleme veritabanında (sofra_test) fiyat denemesi için. Fotoğraf gelince make_seed.py'de",
          "-- tarifin \"photo\" alanını doldur; tarif o zaman yeni göçe girer.", ""]


def recipe_sql(r, author, license_name, source_url):
    source_name = urlparse(r["source_url"]).netloc.removeprefix("www.")
    method = "CONCAT_WS(CHAR(10 USING utf8mb4), " + ", ".join(q(s) for s in r["steps"]) + ")"
    rows = ["INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, "
            "photo_file, photo_author, photo_license, photo_source_url) VALUES "
            f"({q(r['slug'])}, {q(r['title'])}, {r['cook_minutes']}, {r['servings']}, {method}, {q(source_name)}, "
            f"{q(r['source_url'])}, {q(r['slug'] + '.jpg')}, {q(author)}, {q(license_name)}, {q(source_url)});"]
    for order, (name, amount, unit, used) in enumerate(r["lines"], start=1):
        assert name in known, f"{r['slug']}: bilinmeyen malzeme {name}"
        # Temel malzeme hiç alınmaz. Alınan malzemede 0 = bu tarifte küçük miktar, evde var sayılır.
        assert name not in STAPLES or used == 0, f"{r['slug']}: {name} temel malzeme, miktar 0 olmalı"
        rows.append("INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) "
                    f"SELECT r.id, i.id, {order}, {amount}, {q(unit)}, {round(used, 2)} FROM recipe r, ingredient i "
                    f"WHERE r.slug = {q(r['slug'])} AND i.name = {q(name)};")
    return rows + [""]


for r in RECIPES:
    if r["photo"] is None:
        drafts += recipe_sql(r, "FOTOĞRAF BEKLİYOR", "-", "-")
        continue
    author, license_name, source = r["photo"]
    out += recipe_sql(r, author, license_name, source if source.startswith("http") or not source else COMMONS + source)

open(DST, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
DRAFT = sys.argv[3] if len(sys.argv) > 3 else "data/taslak/fotograf-bekleyen-tarifler.sql"
open(DRAFT, "w", encoding="utf-8", newline="\n").write("\n".join(drafts) + "\n")
ready = sum(1 for r in RECIPES if r["photo"])
print(f"{len(picks)} teklif, {len(seen)} ürün, {len(used_chains)} zincir, {ready} tarif -> {DST}; "
      f"{len(RECIPES) - ready} fotoğraf bekleyen tarif -> {DRAFT}")
