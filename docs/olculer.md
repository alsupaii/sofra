# Ölçü dönüşümleri

Porsiyon modeli için her malzemenin kullanılan miktarı gram, mililitre ya da adet olarak tutulur. Paket sayısı bu miktardan hesaplanır. Değerler `tools/make_seed.py` içinde.

## Kaynaklı değerler

Kaynak: yemek.com, "Su bardağı, çay bardağı ve gram karşılıkları" (https://yemek.com/bardak-olculeri/). 1 su bardağı = 200 ml, 1 su bardağı ≈ 15 yemek kaşığı.

| Malzeme | Ölçü | Gram |
|---|---|---|
| Kuru fasulye | 1 su bardağı | 190 |
| Mercimek | 1 su bardağı | 170 |
| Pirinç | 1 su bardağı | 160 |
| Süt | 1 su bardağı | 200 ml |
| Un | 1 su bardağı | 120 |

Tarifin kendi sayfasından: sütlaçta 1 su bardağı şeker = 180 g, ½ çay bardağı pirinç = 40 g (yemek.com/tarif/sutlac).

## Türetilmiş ya da varsayılan değerler (doğrulanmadı)

| Malzeme | Ölçü | Gram | Not |
|---|---|---|---|
| Tereyağı, salça | 1 yemek kaşığı | 15 | 200 ml / 15 kaşık ≈ 13 ml; kaynaklar 15 ile 24 g arasında |
| Arpa şehriye | 1 kahve fincanı | 55 | Pirincin kahve fincanı değeri kullanıldı |
| Soğan | 1 adet orta / büyük | 120 / 200 | Varsayım |
| Havuç | 1 adet | 80 | Varsayım |
| Patates | 1 adet büyük | 250 | Varsayım |
| Domates | 1 adet orta | 150 | Varsayım |
| Sivri biber | 1 adet | 20 | Varsayım |
| Kapya biber | 1 adet | 150 | Varsayım |
| Buğday nişastası | 1 yemek kaşığı tepeleme | 15 | Varsayım |
| Soya sosu, susam yağı | 1 yemek kaşığı | 15 ml | Tereyağı ile aynı kabul |
| Mısır konservesi | 1 yemek kaşığı | 15 | Varsayım |
| Kaşar (rendelenmiş) | 1 su bardağı | 100 | Varsayım |
| Mozzarella (rendelenmiş) | 1 çay bardağı | 50 | Varsayım |
| Domates sos | 1 su bardağı | 200 | 1 ml = 1 g kabul |
| Kuru maya | 1 paket | 10 | Varsayım |
| Noodle | 1 paket | 70 | Raftaki paketler 70-75 g |
| Sarımsak | 1 diş | 5 | Varsayım |
| Taze zencefil (rendelenmiş) | 1 tatlı kaşığı | 5 | Varsayım |
| Taze soğan | 1 demet | en az 8 dal | Varsayım; ramen 4-5 + 4-5 dal ister |

| Domates | 1 adet büyük | 200 | Varsayım |
| Mor soğan | 1 adet orta / küçük | 120 / 80 | Varsayım |
| Kabak | 1 adet | 200 | Varsayım |
| Kuru maya | 1 tatlı kaşığı / 1 çay kaşığı | 3 / 2 | Varsayım |
| Kültür mantarı | 1 kase | 100 | yemek.com vejetaryen pizzadaki "100 g kültür mantarı" ile aynı kabul |
| Rendelenmiş peynir | 1 kase | 100 | 1 su bardağı ile aynı kabul |
| Mısır konservesi | 1 kutu | 340 | Raftaki yaygın kutu |
| Tavuk göğsü | 1 dilim | 150 | Varsayım |
| Esmer şeker | ¼ ABD bardağı (4 yemek kaşığı) | 55 | Bastırılmış esmer şeker; varsayım |
| Taze zencefil | 1 yemek kaşığı | 10 | 2 tatlı kaşığı kabul |

Fotoğrafı Samet'in verdiği tarifler (16.10, 3. tur): tarif fotoğrafa en çok uyan kaynaktan alındı. Tavuk sote cookingorgeous.com (mantarlı), fırın sütlaç chocolatesandchai.com, zencefilli soya soslu tavuk budgetbytes.com (sayfa bot koruması yüzünden açılmadı; tarif kartı kaynağı gösteren offthemuck.com kopyasından okundu). Pizzalar yemek.com: kavurmalı, sucuklu, tavuklu, sebzeli. "2 pizza" çıkaran tarifler 4 kişilik kabul edildi. İngilizce tariflerde 1 tsp = 1 tatlı kaşığı, 1 tbsp = 1 yemek kaşığı. Kemiksiz tavuk but markette "pirzola" ya da "but ızgara" adıyla satılır.

Eşleştirmeler (16.10): "yeşil biber" → sivri biber; "kırmızı biber" → kapya biber; "domates sos" → rendelenmiş domates ya da domates püresi (markette "domates sos" adlı ürün yok); ramendeki "tavuk" → tavuk göğsü; "1 paket ramen" → noodle. Pizza 2 orta boy çıkarır, 4 kişilik kabul edildi.
Küçük miktar (1 çay kaşığı şeker, 1 yemek kaşığı un) o tarifte evde var sayılır: satırda alınacak miktar 0.

Dökme sebze (16.10'dan beri) tartıyla fiyatlanır: kullanılan gram × kilo fiyatı. Bu yüzden adet ağırlığı varsayımları fiyatı doğrudan etkiler. Örnek: orta soğan 120 g yerine 150 g olsaydı, 2 soğan Migros'ta 8,39 ₺ yerine 10,49 ₺ olurdu.
Ölçüler yaklaşık olduğu için paketi %5'ten az aşan miktar ikinci paket saydırmaz (`RecipeLine.TOLERANCE`).

## Sporcu tarifleri (16.10, 4. tur)

Kaynak: yemek.com bulgurlu tavuk, protein dolu puding ("Spor Yapanlara"), fit nugget. Fiyat yalnız bağlı mağazadan (CarrefourSA).

| Malzeme | Ölçü | Gram | Not |
|---|---|---|---|
| Bulgur | 1 çay bardağı | 80 | ½ çay bardağı pirinç = 40 g (yemek.com/tarif/sutlac) ile aynı kabul |
| Yoğurt | 1 yemek kaşığı | 15 | Salça ile aynı kabul |
| Domates salçası | 1 tatlı kaşığı | 5 | Varsayım |
| Muz | 1 adet büyük boy | 200 | Varsayım; tartıyla fiyatlanır |
| Fıstık ezmesi | 1 yemek kaşığı | 15 | Varsayım |
| Bal | 1 tatlı kaşığı | 7 | Varsayım |
| Tavuk göğsü | 1 adet (bütün fileto) | 250 | Varsayım |
| Yulaf ezmesi | 1 kase | 80 | 1 su bardağı kabul; varsayım |

Fit nugget tarifi "20 adet orta boy" yazar; 2 kişilik kabul edildi. Tam buğday unu (1 yemek kaşığı) "Un" satırında evde var sayılır. Protein tozu marketfiyati.org.tr'de hiçbir zincirde yok; bu yüzden protein tozlu tarif eklenmedi.

## Kategoriler (17.10, 5. tur)

42 yeni tarif yemek.com'dan (`tools/make_v12.py`). Fiyat yalnız CarrefourSA'dan. Aşağıdaki değerler varsayımdır, doğrulanmadı.

| Malzeme | Ölçü | Gram | Not |
|---|---|---|---|
| Patates | 1 adet orta | 170 | |
| Un | 1 çay bardağı | 60 | 1 su bardağı 120 g'ın yarısı |
| Toz şeker | 1 çay bardağı | 90 | 1 su bardağı 180 g'ın yarısı |
| Yoğurt | 1 su bardağı / 1 çay bardağı | 200 / 100 | 1 ml = 1 g kabul |
| Mısır unu | 1 su bardağı | 140 | |
| İrmik | 1 su bardağı | 150 | |
| Nohut (kuru) | 1 su bardağı | 180 | |
| Haşlanmış nohut | 1 su bardağı | 160 | |
| Yeşil mercimek | 1 su bardağı | 170 | Kırmızı mercimekle aynı kabul |
| İnce bulgur | 1 su bardağı | 160 | 1 çay bardağı bulgur 80 g'ın iki katı |
| Tahin | ½ su bardağı | 120 | |
| Çam fıstığı | ½ su bardağı | 70 | |
| Ceviz (dövülmüş) | ½ su bardağı | 50 | |
| Kakao | 1 yemek kaşığı | 7 | |
| Hindistan cevizi | 1 yemek kaşığı | 5 | |
| Antep fıstığı (toz) | 1 yemek kaşığı | 8 | |
| Yulaf ezmesi | 1 yemek kaşığı | 8 | |
| Beyaz peynir | 1 dilim | 20 | |
| Pastırma | 1 dilim | 10 | |
| Tavuk but (kemiksiz) | 1 adet | 110 | |
| Tavuk göğsü | 1 adet küçük | 200 | |
| Közlenmiş biber | 1 adet | 40 | |
| Ispanak | 1 dal | 10 | |
| Kemer patlıcan | 1 adet | 200 | Tartıyla fiyatlanır |
| Elma | 1 adet büyük | 200 | Tartıyla fiyatlanır |
| Limon | 1 adet / 1 dilim | 120 / 15 | Tartıyla fiyatlanır |
| Mısır konservesi | 1 küçük kutu | 210 | Raftaki Tat Mısır 210 g |
| Vegan çikolata | 1 kase | 140 | 2 paket |
| Kaşar (rendelenmiş) | 1 yemek kaşığı | 7 | 1 su bardağı 100 g ≈ 15 kaşık |

Balık: 1 çipura = 400 g. 2 levrek filetosu = 1 bütün levrek, 400 g (mağaza levreği bütün satar). 1 somon filetosu = 200 g. 1 mezgit filetosu = 150 g. 4 orta uskumru = 500 g fileto (mağaza uskumruyu fileto satar). Arnavut ciğeri tarifi kuzu ciğeri yazar; mağazada yalnız dana karaciğer var.

Eşleştirmeler: "kırmızı soğan" → mor soğan; "köy biberi", "yeşil biber" → sivri biber; "cherry domates" → domates; "ayçiçek yağı" → sıvı yağ; "vanilya" → vanilin; "domates püresi" → domates sos. "Limon suyu" evde var sayılır; tarif "2 adet limon" derse limon satın alınır.

Süs ya da servis için yazılan yeşillik (dereotu, roka, nar) listeye girmedi; adımda "istersen" diye geçer. Tarifin asıl malzemesi olan yeşillik (kısırda maydanoz, nane, taze soğan) listede kalır ve "Mağazada yok" yazar: demetle satılan yeşillik marketfiyati.org.tr'de hiçbir zincirde yok.

CarrefourSA'nın fiyat endeksinde çiğ kırmızı et (kıyma, kuşbaşı) yok. Bu yüzden etli tarifler mağazanın sattığı etten seçildi: sucuk, kavurma, pastırma, dana karaciğer. Köfte, karnıyarık gibi kıymalı tarif eklenmedi.
