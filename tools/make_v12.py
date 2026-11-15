"""V12 göçü: 7 kategori (etli, tavuklu, balık, sporcu, tatlı, sağlıklı, vegan) + 42 yeni tarif (Samet 17.10).
Kullanım: python tools/make_v12.py data/snapshot/2026-10-17-5-kategoriler.json src/main/resources/db/migration/V12__kategoriler.sql

Tarifler yemek.com'dan; adımlar sade dille yeniden yazıldı. Fiyat yalnız bağlı mağazadan (CarrefourSA).
Yeni tariflerin fotoğrafı yok: Samet gönderecek (docs/foto-listesi.md). photo_file boş = "fotoğraf bekleniyor".
Gram karşılıkları ve varsayımlar: docs/olculer.md. V10'dan sonra tarif ve ürün silinmez: yalnız INSERT.
recipe_tag ise siparişe bağlı değil: etiketler baştan yazılır.
"""
import json
import sys
from datetime import datetime

SRC, DST = sys.argv[1], sys.argv[2]
STORE = "carrefour"
data = json.load(open(SRC, encoding="utf-8"))

# malzeme adı -> snapshot anahtar kelimeleri (birden çok ürün olabilir; uygulama en ucuz paketi seçer)
PRODUCTS = {
    "Karaciğer": ["karaciğer"], "Pastırma": ["pastırma"], "Makarna": ["makarna"], "Ton balığı": ["ton balığı"],
    "Somon": ["somon"], "Hamsi": ["hamsi"], "Mısır unu": ["mısır unu"], "Çipura": ["çipura"], "Levrek": ["levrek"],
    "Karides": ["karides"], "Mezgit": ["mezgit"], "Uskumru": ["uskumru"], "Limon": ["limon"],
    "Patlıcan": ["patlıcan"], "Taze fasulye": ["taze fasulye"], "Ispanak": ["ıspanak"],
    "Yeşil mercimek": ["yeşil mercimek"], "Nohut": ["nohut"], "Haşlanmış nohut": ["haşlanmış nohut"],
    "İnce bulgur": ["köftelik bulgur"], "Tahin": ["tahin"], "Nar ekşisi": ["nar ekşisi"], "İrmik": ["irmik"],
    "Hindistan cevizi": ["hindistan cevizi"], "Bitter çikolata": ["bitter çikolata", "bitter kuvertür"],
    "Vegan çikolata": ["vegan çikolata"], "Çam fıstığı": ["çam fıstığı"], "Antep fıstığı": ["antep fıstığı"],
    "Ceviz": ["ceviz"], "Elma": ["elma"], "Beyaz peynir": ["beyaz peynir"], "Közlenmiş biber": ["közlenmiş biber"],
}
LOOSE = {"Çipura", "Levrek", "Limon", "Patlıcan", "Taze fasulye", "Elma"}  # tartıyla satılır
NEW_STAPLES = ["Sumak", "Kişniş", "Karbonat", "Defne yaprağı", "Biberiye", "Vanilin"]
# Demetle satılan yeşillik marketfiyati.org.tr'de hiçbir zincirde yok: ürünsüz malzeme = "Mağazada yok".
NO_PRODUCT = ["Maydanoz", "Dereotu", "Taze nane"]

TAGS = {
    "etli": ["etli-kuru-fasulye", "kavurmali-pizza", "sucuklu-pizza", "sucuklu-yumurta", "arnavut-cigeri",
             "ciger-sote", "kavurmali-yumurta", "sucuklu-makarna", "sucuklu-pide", "pastirmali-kuru-fasulye"],
    "tavuklu": ["tavuk-sote", "zencefilli-soya-soslu-tavuk", "tavuklu-pizza", "ramen", "bulgurlu-tavuk", "fit-nugget",
                "tavuk-sis", "firinda-patatesli-tavuk", "tavuklu-pilav", "tavuklu-makarna", "tavuklu-nohut-salatasi"],
    "balik": ["ton-balikli-makarna", "firinda-somon", "hamsi-tava", "cipura-bugulama", "firinda-levrek",
              "karides-guvec", "karides-tava", "mezgit-tava", "firinda-mezgit", "firinda-uskumru"],
    "sporcu": ["bulgurlu-tavuk", "protein-dolu-puding", "fit-nugget", "tavuk-sis", "firinda-somon", "firinda-mezgit",
               "tavuklu-nohut-salatasi", "yulafli-omlet", "fit-pankek", "ispanakli-omlet"],
    "tatli": ["firin-sutlac", "protein-dolu-puding", "irmik-helvasi", "revani", "islak-kek", "muhallebi", "brownie",
              "un-helvasi", "elmali-kurabiye", "vegan-brownie"],
    "saglikli": ["etsiz-kuru-fasulye", "mercimek-corbasi", "menemen", "tavuk-sote", "bulgurlu-tavuk",
                 "protein-dolu-puding", "fit-nugget", "tavuk-sis", "firinda-somon", "firinda-mezgit", "cipura-bugulama",
                 "tavuklu-nohut-salatasi", "humus", "zeytinyagli-taze-fasulye", "ispanak-yemegi",
                 "yesil-mercimek-yemegi", "kisir", "mercimek-koftesi"],
    "vegan": ["humus", "zeytinyagli-taze-fasulye", "imam-bayildi", "ispanak-yemegi", "patates-yemegi",
              "yesil-mercimek-yemegi", "etsiz-nohut-yemegi", "mercimek-koftesi", "kisir", "vegan-brownie"],
}

Y = "https://yemek.com/tarif/"
# (slug, başlık, dakika, kişi, adımlar, satırlar)
# satır: (malzeme, sayı, birim, alınacak miktar g/ml/adet; 0 = evde var)
RECIPES = [
    # --- etli ---
    ("sucuklu-yumurta", "Sucuklu yumurta", 10, 2, [
        "Sucuğu ince dilimle.",
        "Tereyağını tavada erit. Sucuk dilimlerini aralıklı diz.",
        "Orta ateşte, ara ara çevirerek sucuklar renk alıp yağını salana kadar pişir.",
        "Yumurtaları sarısını dağıtmadan sucukların ortasına kır.",
        "Kısık ateşte, akı beyazlayana kadar pişir. Sıcak servis et."], [
        ("Sucuk", 100, "g", 100), ("Yumurta", 2, "adet", 2), ("Tereyağı", 0.5, "yemek kaşığı", 8),
        ("Tuz", 0.25, "çay kaşığı", 0)]),
    ("arnavut-cigeri", "Arnavut ciğeri", 30, 4, [
        "Ciğerin zarını ayıkla, kuşbaşı doğra. Süzgeçte kanını süzdür.",
        "Unu, tuzu ve karbonatı karıştır. Ciğerleri bu una bula, fazla unu süzgeçte silkele.",
        "1 su bardağı yağı tavada ısıt, ciğerleri kızart. Pişmeye başlayınca toz biberi ve kişnişi ekle.",
        "Ciğerleri yağını süzerek kaseye al.",
        "Patatesi küp doğra. Ayrı tavada 2 su bardağı yağda kızart, ciğere ekle.",
        "Mor soğanı piyazlık doğra, tuzla ov. Sumak ve maydanozu ekle.",
        "Soğanlı karışımı ciğere ekle, harmanla."], [
        ("Karaciğer", 600, "g", 600), ("Un", 1, "çay bardağı", 60), ("Patates", 2, "adet orta boy", 340),
        ("Mor soğan", 1, "adet", 120), ("Maydanoz", 0.5, "demet", 1), ("Sıvı yağ", 3, "su bardağı", 0),
        ("Tuz", 2, "çay kaşığı", 0), ("Karbonat", 1, "çay kaşığı", 0), ("Toz kırmızı biber", 1.5, "çay kaşığı", 0),
        ("Kişniş", 1, "çay kaşığı", 0), ("Sumak", 1, "çay kaşığı", 0)]),
    ("ciger-sote", "Ciğer sote", 30, 2, [
        "Ciğeri küçük doğra. Yağla birlikte tavaya al, kavur.",
        "Ciğer pişmeye başlayınca piyazlık doğranmış soğanı ekle, kavurmaya devam et.",
        "Baharatları ve tuzu ekle, ocağı kapat."], [
        ("Karaciğer", 500, "g", 500), ("Soğan", 1, "adet orta boy", 120), ("Sıvı yağ", 2, "yemek kaşığı", 0),
        ("Tuz", 1, "çay kaşığı", 0), ("Karabiber", 1, "çay kaşığı", 0), ("Toz kırmızı biber", 1, "çay kaşığı", 0)]),
    ("kavurmali-yumurta", "Kavurmalı yumurta", 15, 2, [
        "Kavurmayı küçük parçalara ayır.",
        "Tavayı ısıt. Kavurmayı orta ateşte, renk alıp yağını salana kadar kavur.",
        "Yumurtaları sarısını dağıtmadan tavaya kır. Üstüne tuz serp.",
        "Kapağı kapat. Kısık ateşte, akı koyulaşana kadar pişir."], [
        ("Kavurma", 150, "g", 150), ("Yumurta", 2, "adet", 2), ("Tuz", 0.5, "çay kaşığı", 0)]),
    ("sucuklu-makarna", "Sucuklu makarna", 35, 2, [
        "Suyu kaynat. Tuz ve biraz yağ ekle, makarnayı paketteki süre kadar haşla, süz.",
        "Makarnayı 1 yemek kaşığı sıvı yağ ve 1 yemek kaşığı tereyağıyla karıştır.",
        "Sucuğu küçük doğra. Kalan tereyağında hafifçe kavur.",
        "Domates ve biber salçasını ekle, 1-2 dakika kavur.",
        "Suyu, kekiği, naneyi ve tuzu ekle. Sos koyulaşınca ocaktan al.",
        "Sosu makarnaya dök, karıştır. Sıcak servis et."], [
        ("Makarna", 0.5, "paket", 250), ("Sucuk", 100, "g", 100), ("Tereyağı", 20, "g", 20),
        ("Domates salçası", 1, "yemek kaşığı", 15), ("Biber salçası", 1, "tatlı kaşığı", 5),
        ("Sıvı yağ", 1, "yemek kaşığı", 0), ("Kekik", 1, "çay kaşığı", 0), ("Kuru nane", 1, "çay kaşığı", 0),
        ("Su", 1, "çay bardağı", 0), ("Tuz", 1, "tutam", 0)]),
    ("sucuklu-pide", "Sucuklu pide", 75, 4, [
        "Ilık suyu, şekeri ve mayayı karıştır. 5 dakika beklet.",
        "Zeytinyağını ve tuzu ekle. Unu azar azar ekleyip yoğur. Hamuru yarım saat dinlendir.",
        "Hamuru pide şeklinde aç. Ortasına rendelenmiş kaşarı yay, kenarlarını üstüne kıvır.",
        "Pideyi fırın kâğıdı serili tepsiye koy. 180 °C fırında 20 dakika pişir.",
        "Kaşar eriyince ince dilimlenmiş sucuğu yay. 10 dakika daha pişir."], [
        ("Un", 4, "su bardağı", 480), ("Kuru maya", 1, "paket", 10), ("Sucuk", 200, "g", 200),
        ("Kaşar peyniri", 120, "g", 120), ("Toz şeker", 1, "tatlı kaşığı", 0), ("Zeytinyağı", 2, "yemek kaşığı", 0),
        ("Tuz", 1, "tatlı kaşığı", 0), ("Su", 2, "su bardağı", 0)]),
    ("pastirmali-kuru-fasulye", "Pastırmalı kuru fasulye", 75, 5, [
        "Fasulyeyi bir gece önceden suda beklet.",
        "Fasulyeyi düdüklü tencerede 10 dakika pişir.",
        "Ayrı tencerede zeytinyağını ısıt. Doğranmış soğanı kavur.",
        "Salçayı ve domates püresini ekle, kavurmaya devam et.",
        "Fasulyeyi, baharatları ve tuzu ekle. Üstünü geçecek kadar su koy, 10 dakika pişir.",
        "Pişmeye yakın doğranmış pastırmayı ekle. Sıcak servis et."], [
        ("Kuru fasulye", 2, "su bardağı", 380), ("Soğan", 1, "adet büyük boy", 200), ("Pastırma", 4, "dilim", 40),
        ("Biber salçası", 2, "yemek kaşığı", 30), ("Domates sos", 1, "çay bardağı", 100),
        ("Zeytinyağı", 4, "yemek kaşığı", 0), ("Tuz", 1, "çay kaşığı", 0), ("Karabiber", 1, "çay kaşığı", 0),
        ("Toz kırmızı biber", 1, "çay kaşığı", 0), ("Su", 3, "su bardağı", 0)]),
    # --- tavuklu ---
    ("tavuk-sis", "Tavuk şiş", 90, 2, [
        "Tavuğu iri küp doğra.",
        "Bir kasede süt, zeytinyağı, rendelenmiş sarımsak, tuz ve baharatları karıştır.",
        "Tavuğu ekle, karıştır. Kasenin üstünü kapat, buzdolabında en az 1 saat beklet.",
        "Tavukları şişe geçir, fırın tepsisine diz.",
        "200 °C fırında üstleri kızarana kadar pişir."], [
        ("Tavuk göğsü", 500, "g", 500), ("Süt", 4, "yemek kaşığı", 60), ("Sarımsak", 1, "diş", 5),
        ("Zeytinyağı", 2, "yemek kaşığı", 0), ("Tuz", 1, "tutam", 0), ("Toz kırmızı biber", 1, "tutam", 0),
        ("Kekik", 1, "tutam", 0), ("Karabiber", 1, "tutam", 0), ("Pul biber", 1, "tutam", 0)]),
    ("firinda-patatesli-tavuk", "Fırında patatesli tavuk", 50, 4, [
        "Sos için biber salçası, rendelenmiş sarımsak, zeytinyağı, toz biber, yoğurt, tuz ve karabiberi karıştır.",
        "Tavuk butlarını fırın kabına diz. Sosu üstüne gezdir.",
        "Patatesi elma dilimi doğra, tavukların arasına diz.",
        "Domatesi ve biberi dilimle, üstüne diz.",
        "Kabın kenarından 1 çay bardağı su ekle.",
        "Kabın üstü açık, 190 °C fırında 35-40 dakika, tavuklar kızarana kadar pişir."], [
        ("Tavuk but", 6, "adet kemiksiz", 660), ("Patates", 2, "adet orta boy", 340),
        ("Domates", 1, "adet büyük boy", 200), ("Sivri biber", 1, "adet", 20),
        ("Biber salçası", 1, "yemek kaşığı tepeleme", 20), ("Sarımsak", 2, "diş", 10),
        ("Yoğurt", 1.5, "yemek kaşığı", 22), ("Zeytinyağı", 0.5, "çay bardağı", 0),
        ("Toz kırmızı biber", 1, "tatlı kaşığı", 0), ("Tuz", 1, "çay kaşığı", 0), ("Karabiber", 1, "çay kaşığı", 0),
        ("Su", 1, "çay bardağı", 0)]),
    ("tavuklu-pilav", "Tavuklu pilav", 40, 6, [
        "Pirinci yıka, pişireceğin zamana kadar ılık suda beklet.",
        "Tavuğu tencereye al, üstünü geçecek kadar su koy. İyice haşla. Suyunu sakla.",
        "Tavuk biraz soğuyunca didikle.",
        "Pilav tenceresinde tereyağını erit. Süzülmüş pirinci birkaç dakika kavur.",
        "Tavuğu, 1 su bardağı tavuk suyunu, 2 su bardağı sıcak suyu, tuzu ve karabiberi ekle.",
        "Kapağı kapat, kısık ateşte pirinç suyunu çekene kadar pişir.",
        "Ocağı kapat. Kapağın altına kâğıt havlu koy, pilavı demlendir."], [
        ("Tavuk göğsü", 500, "g", 500), ("Pirinç", 2, "su bardağı", 320), ("Tereyağı", 3, "yemek kaşığı", 45),
        ("Su", 3, "su bardağı", 0), ("Tuz", 1, "tatlı kaşığı", 0), ("Karabiber", 0.5, "çay kaşığı", 0)]),
    ("tavuklu-makarna", "Tavuklu makarna", 40, 3, [
        "Tencerede zeytinyağını ısıt. Doğranmış soğanı kavur.",
        "Küp doğranmış tavuğu ve rendelenmiş sarımsağı ekle, kavur.",
        "Salçayı ve rendelenmiş domatesi ekle.",
        "Toz biber, karabiber ve tuzu ekle. Biraz su koy, sos koyulaşana kadar pişir.",
        "Tuzlu kaynar suda makarnayı 9-10 dakika haşla, süz.",
        "Makarnayı sosla karıştır."], [
        ("Makarna", 0.5, "paket", 250), ("Tavuk göğsü", 1, "adet küçük boy", 200), ("Soğan", 1, "adet orta boy", 120),
        ("Domates", 1, "adet orta boy", 150), ("Sarımsak", 1, "diş", 5), ("Domates salçası", 1, "tatlı kaşığı", 5),
        ("Zeytinyağı", 4, "yemek kaşığı", 0), ("Toz kırmızı biber", 1, "tatlı kaşığı", 0),
        ("Karabiber", 0.5, "çay kaşığı", 0), ("Tuz", 2, "çay kaşığı", 0), ("Su", 5, "su bardağı", 0)]),
    ("tavuklu-nohut-salatasi", "Tavuklu nohut salatası", 25, 2, [
        "Tavuğu üstünü geçecek kadar suda haşla.",
        "Tavuğu didikle. Nohutu bir kaba al.",
        "Doğranmış közlenmiş biberi ve mısırı ekle.",
        "Taze soğanı, dereotunu ve maydanozu doğrayıp ekle.",
        "Tuz, zeytinyağı, limon suyu ve nar ekşisini ekle, karıştır."], [
        ("Tavuk göğsü", 1, "adet", 250), ("Haşlanmış nohut", 1, "su bardağı", 160),
        ("Mısır konservesi", 1, "küçük kutu", 210), ("Közlenmiş biber", 2, "adet", 80),
        ("Dereotu", 0.5, "demet", 1), ("Maydanoz", 0.5, "demet", 1), ("Taze soğan", 2, "dal", 2),
        ("Nar ekşisi", 1, "yemek kaşığı", 15), ("Limon suyu", 0.5, "limon", 0), ("Zeytinyağı", 1, "yemek kaşığı", 0),
        ("Tuz", 1, "çay kaşığı", 0)]),
    # --- balık ---
    ("ton-balikli-makarna", "Ton balıklı makarna", 25, 2, [
        "Makarnayı haşla.",
        "Ayrı tavada sıvı yağı ısıt. Doğranmış soğanı kavur.",
        "Doğranmış biberleri ekle, kavurmaya devam et.",
        "Doğranmış domatesi ve sarımsağı ekle, sotele.",
        "Ton balığını ekle, karıştır.",
        "Süzülmüş makarnayı ekle, karıştır. Hemen servis et."], [
        ("Makarna", 0.5, "paket", 250), ("Ton balığı", 2, "konserve (150 g)", 300), ("Sarımsak", 5, "diş", 25),
        ("Soğan", 1, "adet orta boy", 120), ("Sivri biber", 2, "adet", 40), ("Domates", 2, "adet orta boy", 300),
        ("Sıvı yağ", 2, "yemek kaşığı", 0), ("Tuz", 1, "tatlı kaşığı", 0)]),
    ("firinda-somon", "Fırında somon", 85, 2, [
        "Sarımsağı döv. Zeytinyağı, tuz ve limon suyuyla karıştır.",
        "Sosu somonların üstüne dök. Üstünü kapat, buzdolabında 1 saat beklet.",
        "Tepsiye yağlı kâğıt ser. Somonları sostan çıkarıp kâğıda koy. Üstüne kekik serp.",
        "200 °C fırında 15-20 dakika pişir.",
        "İstersen doğranmış dereotu ve limon dilimiyle servis et."], [
        ("Somon", 2, "adet fileto", 400), ("Sarımsak", 2, "diş", 10), ("Zeytinyağı", 0.5, "çay bardağı", 0),
        ("Limon suyu", 1, "limon", 0), ("Kekik", 1, "tutam", 0), ("Tuz", 1, "çay kaşığı", 0)]),
    ("hamsi-tava", "Hamsi tava", 25, 4, [
        "Hamsiyi temizle, soğuk suda yıka, suyunu süz.",
        "Geniş tavada sıvı yağı ısıt.",
        "Mısır ununu tuzla karıştır. Hamsileri una bula.",
        "Hamsileri kuyrukları içe gelecek şekilde tavaya diz.",
        "Altı kızarınca tavanın üstüne bir tava kapatıp ters çevir. Öteki yüzünü de kızart.",
        "Tavanın üstüne tabak koyup hamsiyi tabağa çevir."], [
        ("Hamsi", 500, "g", 500), ("Mısır unu", 0.75, "su bardağı", 105), ("Sıvı yağ", 8, "yemek kaşığı", 0),
        ("Tuz", 1, "çay kaşığı", 0)]),
    ("cipura-bugulama", "Çipura buğulama", 40, 2, [
        "Zeytinyağını tavada 1 dakika ısıt. Halka doğranmış soğanı diz.",
        "Halka doğranmış biberleri, patatesi ve limonu üstüne diz. İnce doğranmış sarımsağı dağıt.",
        "Tuz serp. Rendelenmiş domatesi ve 1 çay bardağı suyu ekle.",
        "Çipuranın derisine birkaç çizik at, bütün olarak tavaya koy.",
        "Islatılmış yağlı kâğıdı tavanın üstüne ört. 200 °C fırında 25 dakika pişir.",
        "Kâğıdı al, tereyağını sebzelerin üstüne koy. 5 dakika daha pişir.",
        "Doğranmış maydanozu serp, 2-3 dakika dinlendir."], [
        ("Çipura", 1, "adet", 400), ("Domates", 4, "adet", 600), ("Sivri biber", 2, "adet", 40),
        ("Sarımsak", 2, "diş", 10), ("Soğan", 1, "adet orta boy", 120), ("Patates", 1, "adet orta boy", 170),
        ("Limon", 1, "adet", 120), ("Maydanoz", 6, "dal", 1), ("Tereyağı", 0.5, "yemek kaşığı", 8),
        ("Zeytinyağı", 1, "yemek kaşığı", 0), ("Tuz", 1, "tutam", 0), ("Su", 1, "çay bardağı", 0)]),
    ("firinda-levrek", "Fırında levrek", 65, 4, [
        "Mağazadan bütün levrek alınır. Fileto çıkart, derisini ve kılçığını ayıkla.",
        "Patatesi ince halka doğra, kaseye al. Piyazlık soğanı, doğranmış biberi ve sarımsağı ekle.",
        "Tuz, baharat, domates püresi, zeytinyağı ve limon suyunu ekle. Salata gibi karıştır.",
        "Sebzeleri fırın tepsisine al, bastır.",
        "Levreği iri parçalara böl, kalan sosla harmanla. Sebzelerin üstüne diz.",
        "Tepsiyi fırın torbasına koy, ağzını bağla, birkaç yerinden del.",
        "200 °C fırında 45-50 dakika pişir. 10 dakika dinlendir."], [
        ("Levrek", 2, "adet fileto", 400), ("Patates", 4, "adet orta boy", 680), ("Soğan", 1, "adet orta boy", 120),
        ("Sarımsak", 3, "diş", 15), ("Sivri biber", 3, "adet", 60), ("Domates sos", 1, "su bardağı", 200),
        ("Zeytinyağı", 0.5, "çay bardağı", 0), ("Limon suyu", 1, "limon", 0), ("Su", 0.5, "çay bardağı", 0),
        ("Tuz", 2, "çay kaşığı", 0), ("Pul biber", 1, "tutam", 0), ("Kekik", 1, "tutam", 0),
        ("Karabiber", 1, "tutam", 0)]),
    ("karides-guvec", "Karides güveç", 40, 4, [
        "Tereyağında doğranmış soğanı ve halka doğranmış sarımsağı kavur.",
        "Küp doğranmış biberleri ekle, kavur.",
        "Doğranmış domatesi ekle, kavurmaya devam et.",
        "Karidesi ekle, pişir.",
        "Malzemeler yumuşayınca baharatları ve tuzu ekle. Suyunu çekene kadar pişir.",
        "Güveç kaplarına paylaştır. Üstüne rendelenmiş kaşar serp.",
        "200 °C fırında 15 dakika, üstü kızarana kadar pişir."], [
        ("Karides", 200, "g", 200), ("Tereyağı", 1, "yemek kaşığı", 15), ("Soğan", 1, "adet orta boy", 120),
        ("Sarımsak", 2, "diş", 10), ("Domates", 1, "adet orta boy", 150), ("Kapya biber", 1, "adet", 150),
        ("Sivri biber", 1, "adet", 20), ("Kaşar peyniri", 4, "yemek kaşığı rendelenmiş", 30),
        ("Toz kırmızı biber", 1, "çay kaşığı", 0), ("Karabiber", 0.5, "çay kaşığı", 0), ("Tuz", 1, "çay kaşığı", 0)]),
    ("karides-tava", "Karides tava", 40, 3, [
        "Soğanı ve sarımsağı küçük küp doğra. Tereyağı ve zeytinyağında kavur.",
        "Biberleri küçük doğra, ekle, kavur.",
        "Domatesi soy, küp doğra, ekle. Kavurmaya devam et.",
        "Karidesi ekle, iyice pişir.",
        "Baharatları ekle. Malzemeler yumuşayınca ocaktan al.",
        "Üstüne kekik serpip servis et."], [
        ("Karides", 300, "g", 300), ("Tereyağı", 1, "yemek kaşığı", 15), ("Sarımsak", 2, "diş", 10),
        ("Soğan", 1, "adet orta boy", 120), ("Kapya biber", 1, "adet", 150), ("Sivri biber", 1, "adet", 20),
        ("Domates", 1, "adet orta boy", 150), ("Zeytinyağı", 2, "yemek kaşığı", 0),
        ("Karabiber", 0.5, "çay kaşığı", 0), ("Tuz", 1, "çay kaşığı", 0), ("Toz kırmızı biber", 1, "çay kaşığı", 0),
        ("Pul biber", 1, "çay kaşığı", 0), ("Kekik", 1, "tutam", 0)]),
    ("mezgit-tava", "Mezgit tava", 35, 2, [
        "Ayıklanmış mezgitleri yıka, içini temizle.",
        "Mısır ununu tuzla karıştır. Balıkları una bula.",
        "Tavaya sıvı yağı koy. Balıkları yan yana diz.",
        "Orta ateşte, iki yüzünü de çevirerek pişir.",
        "Mor soğan ve limon dilimiyle servis et. İstersen roka ekle."], [
        ("Mezgit", 400, "g", 400), ("Mısır unu", 1, "su bardağı", 140), ("Mor soğan", 2, "dilim", 20),
        ("Limon", 1, "dilim", 15), ("Sıvı yağ", 0.25, "çay bardağı", 0), ("Tuz", 1, "tatlı kaşığı", 0)]),
    ("firinda-mezgit", "Fırında mezgit", 35, 2, [
        "Patatesi ve limonu halka doğra. Domatesleri ikiye böl. Soğanı halka doğra, sarımsağı soy.",
        "Mezgitlere biraz zeytinyağı, tuz ve karabiber sür.",
        "Tepsiye folyo, üstüne fırın kâğıdı ser. Limonları diz, mezgitleri üstüne koy.",
        "Sebzeleri ve biberiyeyi etrafa dağıt. Zeytinyağı, tuz ve karabiber serp.",
        "Üstüne fırın kâğıdı koy. Folyonun kenarlarını kapatarak paket yap.",
        "200 °C fırında 25-30 dakika pişir."], [
        ("Mezgit", 2, "adet fileto", 300), ("Limon", 1, "adet", 120), ("Soğan", 1, "adet orta boy", 120),
        ("Sarımsak", 3, "diş", 15), ("Domates", 4, "adet cherry", 60), ("Patates", 2, "adet orta boy", 340),
        ("Biberiye", 1, "dal", 0), ("Zeytinyağı", 2, "yemek kaşığı", 0), ("Tuz", 1, "çay kaşığı", 0),
        ("Karabiber", 0.5, "çay kaşığı", 0)]),
    ("firinda-uskumru", "Fırında uskumru", 60, 4, [
        "Mağaza uskumruyu fileto satar: 4 orta boy balık yaklaşık 500 g fileto eder.",
        "Soğanı, patatesi ve limonu halka doğra. Sarımsağı ince doğra.",
        "Yarım limonun suyunu, zeytinyağını, sarımsağı, tuzu, kekiği ve toz biberi karıştır.",
        "Balıkları bu sosa bula.",
        "Tepsiye önce patatesleri diz, üstüne sos gezdir. Balıkları üstüne koy.",
        "Defne yaprağını, soğanı ve limon dilimlerini ekle.",
        "200 °C fırında 30 dakika, patatesler yumuşayana kadar pişir."], [
        ("Uskumru", 4, "adet orta boy", 500), ("Soğan", 1, "adet orta boy", 120), ("Patates", 2, "adet orta boy", 340),
        ("Limon", 1, "adet orta boy", 120), ("Sarımsak", 5, "diş", 25), ("Zeytinyağı", 3, "yemek kaşığı", 0),
        ("Toz kırmızı biber", 1, "çay kaşığı", 0), ("Kekik", 1, "tutam", 0), ("Tuz", 2, "çay kaşığı", 0),
        ("Defne yaprağı", 1, "adet", 0)]),
    # --- sporcu ---
    ("yulafli-omlet", "Yulaflı omlet", 10, 1, [
        "Peyniri tabağa al, çatalla ez. Yumurtayı ve sütü ekleyip çırp.",
        "Yulafı, baharatları ve tuzu ekle, karıştır.",
        "Tavada zeytinyağını ısıt. Karışımı dök, tavaya yay, kapağı kapat.",
        "Altı pişince bir kenarından katla, servis et."], [
        ("Yumurta", 2, "adet", 2), ("Beyaz peynir", 2, "dilim", 40), ("Süt", 0.5, "çay bardağı", 50),
        ("Yulaf ezmesi", 2, "yemek kaşığı", 15), ("Zeytinyağı", 2, "yemek kaşığı", 0), ("Tuz", 1, "çay kaşığı", 0),
        ("Pul biber", 1, "çay kaşığı", 0), ("Kekik", 1, "çay kaşığı", 0)]),
    ("fit-pankek", "Fit pankek", 30, 1, [
        "Yulafı robotta incelt.",
        "Yumurtayı kasede çırp. Yoğurdu ekle, yine çırp.",
        "Peyniri ufala, ekle. Maydanozu ve taze soğanı incecik doğrayıp ekle.",
        "Yulafı ve karbonatı ekle, karıştır. Buzdolabında 10-15 dakika beklet.",
        "Yapışmaz tavayı ısıt, zeytinyağını sür.",
        "Her pankek için 2 yemek kaşığı hamur dök. Üstü kabarınca çevir."], [
        ("Yumurta", 1, "adet", 1), ("Yulaf ezmesi", 5, "yemek kaşığı", 40), ("Yoğurt", 5, "yemek kaşığı", 75),
        ("Beyaz peynir", 4, "dilim", 80), ("Maydanoz", 1, "tutam", 1), ("Taze soğan", 1, "dal", 1),
        ("Karbonat", 0.5, "çay kaşığı", 0), ("Zeytinyağı", 1, "tatlı kaşığı", 0)]),
    ("ispanakli-omlet", "Ispanaklı omlet", 17, 1, [
        "Yumurtaları kır, çırp.",
        "Ispanağı ince doğrayıp ekle. Unu, sütü, pul biberi ve tuzu ekle, karıştır.",
        "Tavada zeytinyağını ısıt. Karışımı dök, yay.",
        "Bir yüzü pişince çevir. 2 dakika sonra ocağı kapat."], [
        ("Yumurta", 3, "adet", 3), ("Ispanak", 4, "dal", 40), ("Süt", 2, "yemek kaşığı", 30),
        ("Un", 1, "yemek kaşığı", 0), ("Zeytinyağı", 3, "yemek kaşığı", 0), ("Pul biber", 1, "çay kaşığı", 0),
        ("Tuz", 1, "çay kaşığı", 0)]),
    # --- tatlı ---
    ("irmik-helvasi", "İrmik helvası", 45, 5, [
        "Tereyağını tavada erit. Çam fıstığını kavur.",
        "İrmiği ekle. Kısık ateşte, sürekli karıştırarak 20 dakika kavur.",
        "Şerbet için su, şeker ve sütü küçük tencerede karıştır, kaynat.",
        "Sıcak şerbeti irmiğe azar azar ekle. Sürekli karıştır.",
        "Kısık ateşte 8-10 dakika daha pişir. Kapağı kapatıp demlendir.",
        "Kaselere bastır, ters çevirip çıkar. İstersen tarçın serp."], [
        ("Tereyağı", 3, "yemek kaşığı", 45), ("Çam fıstığı", 0.5, "su bardağı", 70), ("İrmik", 1.5, "su bardağı", 225),
        ("Süt", 1.5, "su bardağı", 300), ("Toz şeker", 1.5, "su bardağı", 270), ("Su", 1.5, "su bardağı", 0),
        ("Tarçın", 2, "tatlı kaşığı", 0)]),
    ("revani", "Revani", 65, 8, [
        "Şerbet için 3 su bardağı suyu ve 2,5 su bardağı şekeri kısık ateşte 30 dakika kaynat.",
        "Limon suyunu ekle, ocaktan al, soğumaya bırak.",
        "Yumurtaları ve 1 çay bardağı şekeri mikserle, şeker eriyene kadar çırp.",
        "Yağı, yoğurdu ve irmiği ekle, çırp.",
        "Unu, kabartma tozunu ve vanilini ekle, çırpmaya devam et.",
        "Karışımı yağlanmış kalıba dök. 180 °C fırında 25-30 dakika pişir.",
        "Ilık revaniye soğuk şerbeti dök. 1-2 saat şerbeti çekmesini bekle.",
        "Dilimle, üstüne hindistan cevizi serp."], [
        ("Yumurta", 3, "adet", 3), ("Toz şeker", 3, "su bardağı", 540), ("İrmik", 1, "su bardağı", 150),
        ("Un", 1.5, "su bardağı", 180), ("Yoğurt", 1, "su bardağı", 200), ("Hindistan cevizi", 2, "yemek kaşığı", 10),
        ("Sıvı yağ", 1, "çay bardağı", 0), ("Kabartma tozu", 1, "paket", 0), ("Vanilin", 1, "paket", 0),
        ("Limon suyu", 0.5, "limon", 0), ("Su", 3, "su bardağı", 0)]),
    ("islak-kek", "Islak kek", 45, 8, [
        "Yumurtaları ve 200 g şekeri mikserle, şeker eriyene kadar çırp.",
        "200 ml sütü ve 1 su bardağı yağı ekle, çırp.",
        "Unu, 3 yemek kaşığı kakaoyu ve kabartma tozunu ekle. Spatulayla karıştır.",
        "Kalıbı yağla, karışımı dök. 180 °C fırında 30-35 dakika pişir.",
        "Sos için 600 ml süt, yarım su bardağı yağ, 150 g şeker ve 2 yemek kaşığı kakaoyu kaynat.",
        "Sosun üçte birini ayır, içinde bitter çikolatayı erit.",
        "Keki 10 dakika soğut. Dilimle, çatalla delikler aç.",
        "Önce sade sosu dök, yarım saat beklet. Sonra çikolatalı sosu dök."], [
        ("Yumurta", 4, "adet büyük boy", 4), ("Toz şeker", 350, "g", 350), ("Süt", 800, "ml", 800),
        ("Kakao", 5, "yemek kaşığı", 35), ("Un", 200, "g", 200), ("Bitter çikolata", 50, "g", 50),
        ("Sıvı yağ", 1.5, "su bardağı", 0), ("Kabartma tozu", 1.5, "paket", 0)]),
    ("muhallebi", "Muhallebi", 20, 4, [
        "Soğuk sütü geniş tencereye al. Unu, nişastayı ve şekeri ekle. Ocağı aç.",
        "Ara ara karıştırarak koyulaşana kadar pişir. Ocağı kapat.",
        "Sıcakken tereyağını ve vanilini ekle, çırp.",
        "Kaselere paylaştır, soğut.",
        "Antep fıstığı ve muz dilimleriyle süsle."], [
        ("Süt", 5, "su bardağı", 1000), ("Toz şeker", 1, "su bardağı", 180),
        ("Buğday nişastası", 3, "yemek kaşığı", 45), ("Un", 0.5, "çay bardağı", 30),
        ("Tereyağı", 1, "tatlı kaşığı", 5), ("Muz", 1, "adet", 150), ("Antep fıstığı", 1, "yemek kaşığı toz", 8),
        ("Vanilin", 1, "paket", 0)]),
    ("brownie", "Brownie", 35, 8, [
        "Çikolatayı parçala. Tereyağıyla benmaride, kısık ateşte erit. Kenara al.",
        "Yumurtaları şekerle en az 4-5 dakika çırp.",
        "Çikolatalı karışımı 3 seferde ekle, yavaşça karıştır.",
        "Unu, kakaoyu ve tuzu ekle. Spatulayla katlayarak karıştır.",
        "Yağlı kâğıt serili kaba dök, düzelt.",
        "180 °C fırında 20-22 dakika pişir. İçi nemli kalmalı.",
        "Oda sıcaklığında soğut, dilimle."], [
        ("Bitter çikolata", 300, "g", 300), ("Tereyağı", 125, "g", 125), ("Yumurta", 3, "adet", 3),
        ("Toz şeker", 0.75, "su bardağı", 120), ("Un", 0.75, "su bardağı", 95), ("Kakao", 1, "yemek kaşığı", 7),
        ("Tuz", 0.5, "çay kaşığı", 0)]),
    ("un-helvasi", "Un helvası", 40, 4, [
        "Şerbet için suyu ve şekeri tencerede eriyene kadar ısıt. Kenara al.",
        "Kalın tabanlı tavada tereyağını erit.",
        "Unu azar azar ekle. Orta ateşte 10-15 dakika, rengi dönene kadar kavur.",
        "Ilık şerbeti azar azar ekle, sürekli karıştır.",
        "Helva koyulaşıp katılaşınca kaşıkla şekil ver."], [
        ("Tereyağı", 170, "g", 170), ("Un", 1.5, "su bardağı", 180), ("Toz şeker", 1, "su bardağı", 180),
        ("Su", 2, "su bardağı", 0)]),
    ("elmali-kurabiye", "Elmalı kurabiye", 45, 10, [
        "Elmaları rendele. Yarım su bardağı şekerle tavada karamelleşene kadar pişir.",
        "Dövülmüş cevizi ve tarçını ekle, karıştır.",
        "Hamur için tereyağı, sıvı yağ, yoğurt, kalan şeker, limon suyu ve karbonatı yoğur.",
        "Unu azar azar ekle. Ele yapışmayan, yumuşak bir hamur yap.",
        "Hamuru aç, yuvarlaklar kes. Ortalarına elmalı harç koy, iki yandan katla.",
        "Yağlı kâğıt serili tepsiye diz. 180 °C fırında 20-25 dakika pişir."], [
        ("Elma", 3, "adet büyük boy", 600), ("Toz şeker", 1.25, "su bardağı", 225), ("Ceviz", 0.5, "su bardağı", 50),
        ("Tereyağı", 200, "g", 200), ("Yoğurt", 0.75, "çay bardağı", 75), ("Un", 4.5, "su bardağı", 540),
        ("Sıvı yağ", 1, "çay bardağı", 0), ("Tarçın", 1, "tatlı kaşığı", 0), ("Karbonat", 1, "çay kaşığı", 0),
        ("Limon suyu", 1, "çay kaşığı", 0)]),
    ("vegan-brownie", "Vegan brownie", 60, 9, [
        "Kuru malzemeleri bir kasede karıştır.",
        "Suyu ve yağı ekle, karıştır.",
        "Ufalanmış çikolatayı ekle, yine karıştır.",
        "Yağlı kâğıt serili kaba dök, düzelt.",
        "180 °C fırında 40-45 dakika, kürdan temiz çıkana kadar pişir."], [
        ("Toz şeker", 200, "g", 200), ("Esmer şeker", 100, "g", 100), ("Kakao", 100, "g", 100), ("Un", 200, "g", 200),
        ("Vegan çikolata", 1, "kase", 140), ("Sıvı yağ", 120, "ml", 0), ("Kabartma tozu", 0.5, "tatlı kaşığı", 0),
        ("Vanilin", 1, "tatlı kaşığı", 0), ("Tuz", 1, "çay kaşığı", 0), ("Su", 200, "ml", 0)]),
    # --- vegan ---
    ("humus", "Humus", 75, 4, [
        "Nohutu bir gece ya da en az 4-5 saat ıslat. Suyuna karbonat ekle.",
        "Suyunu süz, nohutu durula.",
        "Nohutu tencerede, yumuşayana kadar yaklaşık 45 dakika haşla. Süz.",
        "Nohutu robota al. Tahini, zeytinyağını, limon suyunu, sarımsağı ve tuzu ekle.",
        "Pürüzsüz olana kadar çek. Kimyonu ekle, bir kez daha çek.",
        "Robot zorlanırsa azar azar su ekle.",
        "Tabağa al, üstüne zeytinyağı, toz biber ve kimyon serp."], [
        ("Nohut", 2, "su bardağı", 360), ("Tahin", 0.5, "su bardağı", 120), ("Limon", 2, "adet", 240),
        ("Sarımsak", 2, "diş", 10), ("Karbonat", 1, "tatlı kaşığı", 0), ("Zeytinyağı", 0.5, "çay bardağı", 0),
        ("Tuz", 1.5, "çay kaşığı", 0), ("Kimyon", 1, "tatlı kaşığı", 0), ("Toz kırmızı biber", 1, "tutam", 0),
        ("Su", 2, "yemek kaşığı", 0)]),
    ("zeytinyagli-taze-fasulye", "Zeytinyağlı taze fasulye", 70, 4, [
        "Soğanı piyazlık, soyulmuş domatesi küp doğra.",
        "Fasulyenin kılçığını al, uzunlamasına ikiye kes.",
        "Tencerenin dibine soğanı ser, tuzla.",
        "Fasulyeyi ekle. Üstünü domatesle kapla, tuzla. Yağın yarısını kenarlardan gezdir.",
        "Kapağı kapat. Kısık ateşte, karıştırmadan, sebzeler suyunu çekene kadar pişir.",
        "Kalan yağı gezdir. Bir gece dinlendir, oda sıcaklığında servis et."], [
        ("Taze fasulye", 750, "g", 750), ("Soğan", 3, "adet orta boy", 360), ("Domates", 750, "g", 750),
        ("Zeytinyağı", 1, "çay bardağı", 0), ("Tuz", 2, "çay kaşığı", 0)]),
    ("imam-bayildi", "İmam bayıldı", 75, 4, [
        "Patlıcanları alacalı soy, 10 dakika tuzlu suda beklet.",
        "Soğanı piyazlık, sarımsağı ince, biberi ve 4 domatesi küp doğra.",
        "1 çay bardağı zeytinyağında soğanı tuzla pembeleşene kadar kavur.",
        "Domatesi, sarımsağı, biberi, şekeri ve karabiberi ekle. Kısık ateşte 10 dakika sotele.",
        "Patlıcanları durula, kurula. 2 su bardağı zeytinyağında her yüzünü kızart.",
        "Patlıcanları tencereye yan yana diz. Ortalarını yarıp cep aç, harcı doldur.",
        "2 su bardağı sıcak su ekle. Kapağı kapalı, kısık ateşte 20 dakika pişir.",
        "Sos için 3 yemek kaşığı zeytinyağında rendelenmiş domatesi ve salçayı tuzla kavur.",
        "Sosu tabağa al, ılık imam bayıldıyı üstüne koy."], [
        ("Patlıcan", 5, "adet kemer", 1000), ("Soğan", 3, "adet orta boy", 360), ("Sarımsak", 8, "diş", 40),
        ("Domates", 5, "adet orta boy", 750), ("Sivri biber", 4, "adet", 80), ("Domates salçası", 1, "tatlı kaşığı", 5),
        ("Toz şeker", 2, "çay kaşığı", 0), ("Zeytinyağı", 3.5, "su bardağı", 0), ("Tuz", 1, "çay kaşığı", 0),
        ("Karabiber", 1, "çay kaşığı", 0), ("Su", 2, "su bardağı", 0)]),
    ("ispanak-yemegi", "Ispanak yemeği", 25, 4, [
        "Ispanağı yıka, doğra.",
        "Tencerede sıvı yağı ısıt. Doğranmış soğanı renk alana kadar kavur.",
        "Salçaları ekle, kokusu çıkana kadar kavur.",
        "Ispanağı ekle, kavur. Pirinci ekle, bir kez karıştır.",
        "4-5 su bardağı kaynar su ve tuz ekle.",
        "Kaynayınca ocağı kıs. Pirinç pişene kadar pişir."], [
        ("Ispanak", 500, "g", 500), ("Soğan", 1, "adet orta boy", 120), ("Domates salçası", 1, "yemek kaşığı", 15),
        ("Biber salçası", 1, "tatlı kaşığı", 5), ("Pirinç", 0.5, "su bardağı", 80), ("Sıvı yağ", 1, "yemek kaşığı", 0),
        ("Tuz", 1, "çay kaşığı", 0), ("Su", 5, "su bardağı", 0)]),
    ("patates-yemegi", "Patates yemeği", 30, 2, [
        "Patatesi soy, yıka, küp doğra.",
        "Tencerede zeytinyağını ısıt. İnce doğranmış soğanı pembeleşene kadar kavur.",
        "Salçayı ekle, kokusu çıkana kadar kavur.",
        "Patatesi ekle, karıştır. Üstünü geçecek kadar sıcak su koy.",
        "Tuzu ve karabiberi ekle. Kapağı kapat, kısık ateşte patates yumuşayana kadar pişir."], [
        ("Patates", 4, "adet orta boy", 680), ("Soğan", 1, "adet büyük boy", 200), ("Biber salçası", 1, "yemek kaşığı", 15),
        ("Zeytinyağı", 4, "yemek kaşığı", 0), ("Su", 1.5, "su bardağı", 0), ("Tuz", 1, "çay kaşığı", 0),
        ("Karabiber", 0.5, "çay kaşığı", 0)]),
    ("yesil-mercimek-yemegi", "Yeşil mercimek yemeği", 40, 4, [
        "Mercimeği yıka, süz, tencereye al.",
        "Üstünü bir parmak geçecek kadar su koy. Kısık ateşte yumuşayana kadar haşla.",
        "Ayrı tencerede zeytinyağını ısıt. Doğranmış soğanı hafif renk alana kadar sotele.",
        "Salçayı ve haşlanmış mercimeği ekle, kısa bir süre sotele.",
        "2,5 su bardağı su ve limon suyunu ekle. Kapağı kapalı pişir.",
        "Ocaktan almaya yakın tuzu, pul biberi ve karabiberi ekle."], [
        ("Yeşil mercimek", 1.5, "su bardağı", 255), ("Soğan", 1, "adet orta boy", 120),
        ("Domates salçası", 1.5, "yemek kaşığı", 22), ("Zeytinyağı", 4, "yemek kaşığı", 0),
        ("Limon suyu", 0.25, "limon", 0), ("Tuz", 0.5, "tatlı kaşığı", 0), ("Karabiber", 1, "çay kaşığı", 0),
        ("Pul biber", 1, "çay kaşığı", 0), ("Su", 5, "su bardağı", 0)]),
    ("etsiz-nohut-yemegi", "Etsiz nohut yemeği", 40, 2, [
        "Nohutu bir gece önceden suda beklet.",
        "Tencerede zeytinyağını ısıt. Doğranmış soğanı kavur.",
        "Salçayı ekle, 2 dakika kavur.",
        "Nohutu ekle, karıştır. Toz biberi, kimyonu ve tuzu ekle.",
        "Üstünü geçecek kadar su koy. Düdüklü tencerede 25 dakika pişir."], [
        ("Nohut", 1, "su bardağı", 180), ("Soğan", 1, "adet orta boy", 120), ("Domates salçası", 1, "yemek kaşığı", 15),
        ("Zeytinyağı", 4, "yemek kaşığı", 0), ("Toz kırmızı biber", 1, "tatlı kaşığı", 0),
        ("Kimyon", 1, "çay kaşığı", 0), ("Tuz", 2, "çay kaşığı", 0), ("Su", 3, "su bardağı", 0)]),
    ("mercimek-koftesi", "Mercimek köftesi", 50, 6, [
        "Mercimeği yıka. Sıcak suda, suyunu çekmeye yakın pişene kadar kaynat.",
        "Ocaktan al. İnce bulguru ekle, kapağı kapat. 15 dakika şişmesini bekle.",
        "Tavada zeytinyağını ısıt. Küçük doğranmış soğanı 5 dakika kavur.",
        "Salçaları, tuzu, pul biberi, kimyonu ve karabiberi ekle. 3-4 dakika kavur.",
        "Soğanlı karışımı mercimekli harca ekle.",
        "Taze soğanı ve maydanozu ince kıy, ekle.",
        "Harcı iyice yoğur. Ceviz büyüklüğünde parçalar al, avucunda sıkıp şekil ver."], [
        ("Kırmızı mercimek", 1.5, "su bardağı", 255), ("İnce bulgur", 1.5, "su bardağı", 240),
        ("Soğan", 2, "adet orta boy", 240), ("Biber salçası", 1, "yemek kaşığı", 15),
        ("Domates salçası", 1, "yemek kaşığı", 15), ("Taze soğan", 5, "adet", 5), ("Maydanoz", 0.5, "demet", 1),
        ("Zeytinyağı", 1, "çay bardağı", 0), ("Tuz", 1.5, "tatlı kaşığı", 0), ("Pul biber", 1, "çay kaşığı", 0),
        ("Kimyon", 1, "çay kaşığı", 0), ("Karabiber", 1, "çay kaşığı", 0), ("Su", 3, "su bardağı", 0)]),
    ("kisir", "Kısır", 25, 6, [
        "İnce bulguru geniş kaseye al. Sıcak suyu ekle.",
        "Kasenin üstünü kapat. 10-15 dakika şişmesini bekle, sonra karıştır.",
        "Salçayı ve zeytinyağını ekle.",
        "Tuzu, pul biberi, limon suyunu ve nar ekşisini ekle.",
        "Doğranmış taze soğanı, naneyi ve maydanozu ekle, karıştır."], [
        ("İnce bulgur", 2, "su bardağı", 320), ("Domates salçası", 2, "yemek kaşığı", 30), ("Limon", 2, "adet", 240),
        ("Nar ekşisi", 0.5, "çay bardağı", 50), ("Taze soğan", 6, "dal", 6), ("Maydanoz", 0.5, "demet", 1),
        ("Taze nane", 0.5, "demet", 1), ("Zeytinyağı", 1, "çay bardağı", 0), ("Tuz", 1, "tatlı kaşığı", 0),
        ("Pul biber", 1, "tatlı kaşığı", 0), ("Su", 1.5, "su bardağı", 0)]),
]


def q(text):
    return "'" + str(text).replace("\\", "\\\\").replace("'", "''") + "'"


def kurus(price):
    return int(round(price * 100))


def timestamp(text):
    return datetime.strptime(text, "%d.%m.%Y %H:%M").strftime("%Y-%m-%d %H:%M:00")


def num(v):
    return ("%g" % v)


slugs = [r[0] for r in RECIPES]
assert len(slugs) == len(set(slugs)) == 42, len(slugs)
for tag, members in TAGS.items():
    assert len(members) >= 10, (tag, len(members))
for r in RECIPES:
    names = [line[0] for line in r[5]]
    assert len(names) == len(set(names)), (r[0], "aynı malzeme iki kez")
    assert 1 <= r[3] <= 12, r[0]
    for line in r[5]:
        assert len(line[2]) <= 30, (r[0], line)

out = ["-- Üretildi: tools/make_v12.py. Kaynak: " + SRC.replace("\\", "/") + " (marketfiyati.org.tr, "
       + data["fetched_at"] + ").",
       "-- Samet 17.10: etli, tavuklu, balık, sporcu, tatlı, sağlıklı, vegan; her birinde en az 10 tarif.",
       "-- Yeni tariflerin fotoğrafı yok (photo_file boş): Samet gönderecek. Liste: docs/foto-listesi.md.", "",
       "-- Etiketler baştan: 'doyurucu' kalktı, 4 yeni etiket geldi. recipe_tag siparişe bağlı değil.",
       "DELETE FROM recipe_tag;",
       "ALTER TABLE recipe_tag MODIFY tag ENUM('etli', 'tavuklu', 'balik', 'sporcu', 'tatli', 'saglikli', 'vegan') "
       "NOT NULL;", ""]

out.append("INSERT INTO ingredient (name, is_staple) VALUES")
rows = ([f"  ({q(n)}, FALSE)" for n in PRODUCTS] + [f"  ({q(n)}, FALSE)" for n in NO_PRODUCT]
        + [f"  ({q(n)}, TRUE)" for n in NEW_STAPLES])
out.append(",\n".join(rows) + ";")
out.append("")

for ing, keywords in PRODUCTS.items():
    for kw in keywords:
        picks = [p for p in data["ingredients"][kw] if p["chain"] == STORE]
        if not picks:
            sys.exit(f"{kw}: {STORE} fiyatı yok")
        p = picks[0]
        weighed = "TRUE" if ing in LOOSE else "FALSE"
        out.append("INSERT INTO product (external_id, title, brand, pack_label, sold_by_weight) VALUES "
                   f"({q(p['external_id'])}, {q(p['title'])}, {q(p['brand'] or '')}, {q(p['pack_label'])}, {weighed}) "
                   "ON DUPLICATE KEY UPDATE id = id;")
        out.append("INSERT INTO ingredient_product (ingredient_id, product_id) SELECT i.id, p.id FROM ingredient i, "
                   f"product p WHERE i.name = {q(ing)} AND p.external_id = {q(p['external_id'])};")
        out.append("INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, "
                   f"index_time) SELECT p.id, c.id, {q(p['depot'])}, {kurus(p['price'])}, {q(p['unit_price'] or '')}, "
                   f"{q(timestamp(p['index_time']))} FROM product p, store_chain c "
                   f"WHERE p.external_id = {q(p['external_id'])} AND c.code = {q(STORE)};")
out.append("")

for (slug, title, minutes, servings, steps, lines) in RECIPES:
    method = "CONCAT_WS(CHAR(10 USING utf8mb4), " + ", ".join(q(s) for s in steps) + ")"
    out.append("INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, "
               "photo_file, photo_author, photo_license, photo_source_url) VALUES "
               f"({q(slug)}, {q(title)}, {minutes}, {servings}, {method}, 'yemek.com', {q(Y + slug + '/')}, "
               "'', '', '', '');")
    for n, (ing, amount, unit, used) in enumerate(lines, 1):
        out.append("INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, amount, unit, used_amount) "
                   f"SELECT r.id, i.id, {n}, {num(amount)}, {q(unit)}, {num(used)} FROM recipe r, ingredient i "
                   f"WHERE r.slug = {q(slug)} AND i.name = {q(ing)};")
    out.append("")

for tag, members in TAGS.items():
    out.append(f"INSERT INTO recipe_tag (recipe_id, tag) SELECT id, {q(tag)} FROM recipe WHERE slug IN ("
               + ", ".join(q(s) for s in members) + ");")

open(DST, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
print(DST, len(out), "satır;", len(RECIPES), "tarif;", {t: len(m) for t, m in TAGS.items()})
