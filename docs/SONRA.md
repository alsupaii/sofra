# Sonra

## Samet'in test hataları (v0.1, v0.2)

Samet'in bulduğu her hata buraya yazılır. Düzeltme zamanını Samet seçer.

| # | Ekran | Ne oldu | Tür (Java/DB ya da görünüm) | Durum |
|---|---|---|---|---|
| 1 | Keşfet, tarif | Fasulye tabağı açılı duruyor, tepeden gibi değil | Görünüm | Düzeltildi 16.10: etsiz için gerçek tepeden fotoğraf (Kuru_Fasulye...JPG, CC0); etli için perspektif düzeltmesi (`tools/plate_topdown.py`, k=0,75). V5 göçü. |
| 2 | Tarif, sepet | Kişi azalınca soğan, patates fiyatı düşmüyor | Java/DB | Düzeltildi 16.10: dökme sebze tartıyla fiyatlanır (V6, `sold_by_weight`). 77/77 test. |

## Ertelenen (konsey 16.10)

- Google ile giriş: gerçek OAuth için Samet'in Google Cloud OAuth istemcisi açması gerekir. Arayüzde devre dışı düğme yok. Sunumda "ileride yapılacak".
- Tat ve diyet soruları, tarif filtresi: en az 15 tarif olunca.
- Yer tutucu görselli tarif: yok. Fotoğrafı gelmeyen tarif Flyway'e girmez.

## Yeni tarifler (Samet 16.10: fotoğraflarını verdi, 8 tarif uygulamada, V8)

- Fotoğraf → tarif: tavuk sote (cookingorgeous, mantarlı), fırın sütlaç (chocolatesandchai), zencefilli soya soslu tavuk (budgetbytes), kavurmalı / sucuklu / tavuklu / sebzeli pizza (yemek.com), ramen (yemek.com). Eski yemek.com sütlaç, tavuk sote ve "ev usulü pizza" çıkarıldı.
- 5 km içindeki gerçek veriyle en ucuz tam market: fırın sütlaç BİM 239,75 ₺; sebzeli pizza A101 432,99 ₺; sucuklu pizza ŞOK 516,55 ₺; kavurmalı pizza CarrefourSA 571,54 ₺; tavuklu pizza CarrefourSA 635,42 ₺; soya soslu tavuk CarrefourSA 372,05 ₺.
- Hiçbir markette tam değil: tavuk sote (CarrefourSA'da yalnız kültür mantarı yok; Migros ve CarrefourSA bu konumda taze mantar satmıyor), ramen (CarrefourSA'da yalnız taze soğan yok).
- Fotoğrafla tarifin farkı: ramen fotoğrafında tofu var, tarifte tavuk. Sucuklu pizza fotoğrafında mozzarella topları ve fesleğen var, tarifte kaşar. Sebzeli pizza fotoğrafındaki küpler peynir; tarifte kabak ve mantar. Sucuklu pizza fotoğrafının ortasında silik bir stok görsel yazısı var.
- 16.10 (4): ilk 5 tarifin Commons fotoğrafları da Samet'in seçtikleriyle değişti (V9). Tarifler yemek.com'da kaldı; etli fasulye fotoğrafı aslında Polonya usulü fasulye yahnisi. Etsiz fasulye fotoğrafında da silik bir stok görsel yazısı var.
- Sipariş tabloları gelince tohum göçleri "sil ve yeniden yaz" yapamaz (yabancı anahtar). O zamandan sonra fiyat güncellemesi ekleme/güncelleme göçü olmalı.

## Plan 2 (bitti listesinin kalanı)

- Giriş ve kayıt (BCrypt).
- Sahte ödeme ekranı, "Demo: ödeme alınmaz" notu, sipariş kaydı (tablolar `cart`, `orders`, `order_item`; view `v_recipe_cost`; saklı yordam `sp_recipe_cost`; tetikleyici).
- Kalan 13 tarif (kaynaklı, lisanslı fotoğraflı, elle eşleştirmeli) ve tam fiyat anlık görüntüsü.
- "Fiyatları güncelle" düğmesi (`LivePriceSource`, sonucu ekranda görünür).
- Pişirme modu, çevrimdışı alışveriş listesi, yüksek kontrast ve büyük yazı modu. (Ses ve adım işaretleme v0.2'de yapıldı.)
- Pazarlama planı (1 sayfa), üç ders için sunum klasörleri.

## Bilinen sınırlar

- Toplama betiği her zincirde yalnız en ucuz paketi saklar. Daha büyük paket daha ucuza gelebilecekken görülmez (ör. 180 g tereyağı için 250 g paket).
- Toplama betiği konserve, hazır yemek, margarin, çikolata yumurta, kırık pirinç gibi yanlış eşleşmeleri dışlıyor (15.10 ve 16.10'da bulundu). Yeni malzeme eklenince başlıklar elle kontrol edilmeli.
- Adet ağırlıkları (soğan, domates...) varsayım: `docs/olculer.md`.
- Fotoğraflar Wikimedia'dan kırpılıp daireye çekildi. Yalnız etsiz fasulye gerçek tepeden çekim. Etli fasulyede perspektif düzeltildi; alttaki taneler hâlâ biraz büyük. Commons'ta tepeden çekilmiş etli kuru fasulye bulunmadı (16.10). Daha iyisi bulunacak ya da Samet çekecek.
- ~~`scripts/canliya-gec.ps1` hâlâ eski jar adını (0.1.0) arıyor~~ → 19.11: jar adını kendisi bulur; tünel yalnız `-Tunel` ile açılır. Sofra yalnız yerelde çalışır (19.11 kararı).
- ~~Fiyat yenilemek yeni göç, test düzeltmesi ve sürüm ister~~ → 20.11: `scripts/fiyat-yenile.ps1` yalnız veritabanına yazar; sürüm gerekmez. Göçteki tohum fiyatı testler için kalır.
- Fiyat farkı (20.11): tarif sayfası aynı ürünlerin bir önceki fiyatına göre farkı yazar. En ucuz ürün değiştiyse o satır farka girmez. Örnek: somon -60,00 ₺ yazar; sarımsak başka ürüne geçtiği için gerçek toplam farkı -61,30 ₺.
- 20.11 akşam yenilemesinde çipura, hindistan cevizi ve irmik 5 km içinde bulunmadı; fiyatları silindi. Yarın yeniden bak.
- Karaciğer (dana), susam yağı ve soya filizi 20.11'de 5 km içinde hiçbir markette yok. Ciğer sote fiyatlanamaz. Piliç ciğeri bağlanmadı: tarif dana ciğeri ister.

## Fikirler

- Sipariş geçmişi, market seçici, favoriler, yorumlar, filtreler, sesle komut.

## v0.3 sonrası (16.10)

- Google ile giriş yok. Samet Google Cloud'da OAuth istemcisi açarsa eklenir.
- ~~Tavuk sote ve ramen tek markette tam değil~~ → v0.4: tek mağaza; eksik ürün "Mağazada yok" yazar, kalan fiyatlanır.
- Tarif altındaki çubuk en eski fiyatın tarihini yazar (15.10), altbilgi en yeniyi (16.10). İki tarih kafa karıştırabilir.
- Teslimat saati sayfa açıkken saat dönerse "Bir teslimat saati seç" hatası verir; seçenekler yenilenir.
- ~~Tanıtım ekranları henüz yok~~ → v0.4: 2 taslak (A, B). 17.10: Samet A'yı seçti, B silindi.

## v0.4 sonrası (16.10)

- CarrefourSA'nın fiyat endeksinde 4 malzeme yok: dana kuşbaşı (etli fasulye), havuç (mercimek), kültür mantarı (tavuk sote, sebzeli pizza), taze soğan (ramen). Demet ve taze ürün endekste hiçbir zincirde yok. CarrefourSA sitesi otomatik erişimi engelliyor (Cloudflare); fiyat oradan alınmadı.
- Sporcu tariflerinin fotoğrafları geçici (Wikimedia Commons). Samet fotoğraf verirse değişir. Bulgurlu tavuk fotoğrafında bütün tavuk var; tarifte küp göğüs.
- Tam paket kuralı küçük miktarda pahalı: 2 kişilik puding 802,85 ₺ (bal, fıstık ezmesi, keten tam paket).
- Tanıtımda seçilen kişi sayısı ve "tanıtımı gördü" bilgisi çerezde. Edge penceresinin çerezi silinirse tanıtım yeniden gelir.

## v0.5 sonrası (17.10)

- 45 tarifin fotoğrafı Samet'ten bekleniyor: `docs/foto-listesi.md`. Fotoğraf gelince `photo_file` yazılır, tarif Keşfet kaydırmasına girer.
- CarrefourSA endeksinde kıyma ve kuşbaşı yok: köfte, karnıyarık gibi kıymalı tarif yok. Mağaza eti satarsa eklenir.
- Kuru incir ve badem CarrefourSA endeksinde yok: yulaf lapası eklenmedi.
- Tam paket kuralı küçük miktarda pahalı: muhallebide süs için 1 kaşık Antep fıstığı 215 ₺'lik paketi aldırır. Kullanıcı "Evde var, çıkar" ile düşürebilir.
- Tanıtımın 2. ekranında Etli, Sağlıklı, Sporcu seçenekleri var. Vegan, tatlı gibi seçenekler fotoğrafları gelince eklenebilir.
