# Sofra: tasarım belgesi (spec)

Tarih: 2026-10-15 · Durum: **onaylandı** (Samet, 2026-10-15; önizleme gösterildi) · Çalışma adı: Sofra
Önizleme: `docs/onizleme/` (gerçek HTML/CSS prototipi, gerçek Migros fiyatları) ve `docs/kanit/onizleme-2026-10-15/` (ekran görüntüleri).
Karar kaynağı: `beyin/Kararlar/Kararlar.md` › `## tarif-market` (konsey, 2.625/3.5).

## 1. Amaç

Türk ev aşçısı bir yemek seçer, tarifi görür, malzemelerin bugünkü gerçek market fiyatını görür ve sipariş verir. Ödeme sahte, veri gerçektir.

Başarı ölçütü: demo internetsiz çalışır. Her fiyatın yanında market adı ve tarih vardır. Her tarifin kaynak linki vardır. Her ekranın ekran görüntüsü kanıtı vardır.

## 2. Üç ders, üç parça

Hocalar birbirini görmez. Sunum üç ayrı parça olarak anlatılır.

| Ders | Sunulacak parça | Kanıt |
|---|---|---|
| Nesne Tabanlı Programlama (Java) | `PriceSource` arayüzü ve iki uygulama. `CartPricingStrategy` stratejisi. `Money` ve `Quantity` kayıtları. Sınıf diyagramı. | Birim testler, `docs/ders-oop/` |
| Veri Tabanları (MySQL) | ER diyagramı, 3NF. İndeks, view, saklı yordam, tetikleyici. | `docs/ders-db/`, SQL betikleri |
| Programlamada Yeni Eğilimler | Üç "kilit çözüm" (bölüm 6). Duyarlı tasarım, erişilebilirlik, ses ve titreşim geri bildirimi. Bir sayfalık pazarlama planı. | `docs/ders-trendler/`, ekran görüntüleri |

## 3. Kapsam sınırı

Gerçek ödeme yok. Gerçek market siparişi yok (sipariş veritabanına yazılan kayıttır). Kazıma yok. Otomatik malzeme eşleştirme yok.
Foodie'nin yerleşimi alınır (fotoğraf kartları, alt sekme çubuğu). Markası, rengi ve görselleri alınmaz.

## 4. Görsel tasarım

**Tasarım okuması:** Türk ev aşçıları için fotoğraf öncelikli, mobil öncelikli tarif ve market uygulaması. Taze pazar hissi, sakin ve net. Yığın: Thymeleaf, htmx, düz CSS (React ve Tailwind yok). `design-taste-frontend` kuralları bu yığına uyarlandı.

**Ayarlar:** DESIGN_VARIANCE 6, MOTION_INTENSITY 5, VISUAL_DENSITY 4. Neden: günlük kullanılan tüketici uygulaması. Fotoğraf öne çıkar, kullanım kolay kalır.

**Palet** (Bekçi'den farklı: soğuk gri nötr + tek yanık turuncu vurgu; bej, pirinç ve mor yok):

| Token | Açık | Koyu |
|---|---|---|
| `--bg` | `#F4F6F5` | `#111815` |
| `--surface` | `#FFFFFF` | `#1A231F` |
| `--ink` | `#15201B` | `#EEF2F0` |
| `--muted` | `#55635D` | `#A3B1AA` |
| `--accent` (dolgu) | `#C2410C` | `#F0652F` |
| `--accent-ink` (dolgu üstü yazı) | `#FFFFFF` | `#111815` |
| `--danger` | `#B42318` (simge + metin ile) | aynı aileden açık ton |

Hesaplanan kontrast (WCAG): beyaz/vurgu 5.18, mürekkep/bg 15.42, soluk/bg 5.81, koyu mod vurgu dolgusu 5.67. Hepsi AA geçer. Dördüncü mod: "Yüksek kontrast" (bölüm 6). Saf siyah ve saf beyaz yok, yüksek kontrast modu hariç.

**Tipografi:** Geist (SIL OFL), kendi sunucumuzdan, iki dosya (`latin` + `latin-ext`) birlikte gerekir. **Doğrulandı (15.10):** ğ Ğ ş Ş ı İ ö Ö ü Ü ç Ç hepsi var ve ekranda doğru görünüyor. **Bulgu:** Geist'te lira işareti (₺, U+20BA) yok. Tarayıcı sistem fontuna düşer; önizlemede düzgün göründü. Her fiyat `tabular-nums` ile yazılır, yedek font zinciri `system-ui, "Segoe UI", Roboto`. Başlık: tracking dar, en çok 2 satır. Gövde: en çok 65 karakter satır.

**Şekil:** Tek ölçek. Düğme: tam hap. Kart ve fotoğraf: 16 px. Giriş alanı: 10 px.

**Simge:** Phosphor (SVG sprite). Elle çizilmiş simge yok. Emoji yok.

**Yerleşim:** Telefonda tek sütun, altta sekme çubuğu (Keşfet, Tarifler, Sepet, Profil), başparmak bölgesinde. Laptopta ızgara, üstte tek satır gezinti (en çok 72 px). Keşfet: bir büyük öne çıkan kart + küçük kartlar (üç eşit kart yok). Sayfa tek temada kalır (açık, koyu ya da sistem).

**Hareket** (her biri bir amaca bağlı, `prefers-reduced-motion`'da durağan):
- Sepete ekle: fotoğraf küçülüp sepet simgesine gider. Amaç: geri bildirim.
- Fiyat değişimi: sayı kısa süre kayar. Amaç: durum değişimi.
- Pişirme modunda adım geçişi: yatay kayma. Amaç: sıra hissi.
- Kart girişi: IntersectionObserver ile yumuşak belirme (`scroll` olay dinleyicisi yok). Amaç: hiyerarşi.
- Sonsuz döngü animasyonu yok. Kaydırma bağlantılı efekt yok.

**Ses ve titreşim** (Bekçi'den fikir olarak alınır, kod yeniden yazılır): Web Audio ile koddan sentez, dosya yok, telif yok. Her ses 20-450 ms. Ses tek başına bilgi taşımaz; her olayın ekranda görsel karşılığı vardır. Ayarlarda aç/kapa ve seviye. Telefonda `navigator.vibrate` kısa titreşim.
Olaylar: `tap`, `add`, `remove`, `step_next`, `order_done`, `error`. Her olayın sesi ayrı ve tek nottan kısa bir figürdür (örnek: `add` yükselen iki kısa ton, `error` alçalan tek ton).

**Yasaklar** (skill'den): ekranda uzun çizgi (em-dash) yok. Kaydırma ipucu yok. Süs noktası yok. Bölüm numarası etiketi yok. Fotoğraf üstüne rozet yok. Sahte sürüm yazısı yok. Üst etiket (eyebrow) en çok üç bölümde bir. Her düğme tek satır ve AA kontrast. Boş, yükleniyor ve hata durumları tasarlanır (yükleniyor için iskelet).

## 5. Ekranlar ve akış

1. Giriş/kayıt (e-posta + parola).
2. Keşfet: tarif kartları (fotoğraf, ad, süre).
3. Tarif: malzeme listesi (Türkçe birim), yapılış, süre, kaynak linki, "Sepete ekle".
4. Sepet: malzeme, ürün adı ve ağırlığı, paket satırı ("1 kg paket, 1 adet kullanılır"), fiyat, tarih, market. Toplamda "tahmini" rozeti. Altta kaynak notu.
5. Ödeme (sahte): adres alanı, kart ekranı, "Demo: ödeme alınmaz" notu.
6. Sipariş onayı. Sipariş veritabanına kaydedilir. Geçmiş ekranı yok.
7. Ayarlar: tema, yüksek kontrast, yazı boyutu, ses ve titreşim, "Fiyatları güncelle" (canlı düğme, sonucu görünür: "Güncellendi: 14:02" ya da "Güncellenemedi, 15.10.2026 fiyatları gösteriliyor").

## 6. Üç kilit çözüm (Yeni Eğilimler dersi)

Her çözüm gerçek bir hayat sorununa tek hamlelik cevaptır (ATM'de güneşte okunmayan QR için yatay ekran gibi).

| Sorun | Çözüm | Teknik |
|---|---|---|
| Elim yağlı, telefona dokunamıyorum | **Pişirme modu**: tek adım, çok büyük yazı, çok büyük "Sonraki" alanı (ekranın alt yarısı), ekran uyanık kalır, sesle adım okunur isteğe bağlı | Screen Wake Lock API, büyük hedefler, `step_next` sesi ve titreşimi |
| Markette sinyal yok | **Çevrimdışı alışveriş listesi**: sepet ve tarifler internetsiz açılır | Servis çalışanı (service worker) + snapshot, `offline.html` |
| Güneşte ekran okunmuyor | **Yüksek kontrast ve büyük yazı** modu, tek dokunuşla açılır | `data-contrast="high"` token seti, 48 px hedefler, yazı ölçeği |

Pazarlama planı (bir sayfa, kod değil): persona (öğrenci ve çalışan ev aşçısı), sorun, değer önerisi ("bu akşam ne pişirsem, kaça gelir?"), rakipler (Jow, market uygulamaları), fiyat dürüstlüğü farkı (tarih ve kaynak her fiyatta).

## 7. Veri

- **Fiyat:** marketfiyati.org.tr (TÜBİTAK BİLGEM) belgesiz JSON arayüzü, 15.10.2026'da denendi ve çalıştı. Tek seferlik kibar toplu betik: tek konum, saniyede en çok 1 istek, tarayıcı kimliği başlığı. Kayıt: ürün, marka, ağırlık, market, depo, fiyat, indirimsiz fiyat, birim fiyat, `indexTime`. Seed SQL deposuna girer. Kullanım şartı yayımlanmamış: ekranda kaynak adı yazılır, veri dağıtılmaz.
- **Konum varsayımı:** Ümraniye/Dudullu (okul). Yanlışsa tek sabit değişir. **Bulgu (15.10):** Arayüz Ümraniye koordinatına rağmen Kadıköy mağazalarını döndürdü ve aynı zincirin ürünleri farklı şubelerden geldi (örnek: Migros Kadıköy Çarşı ve Migros Rasimpaşa). Bu yüzden sepet birimi **zincir**dir, şube değil. Ekranda yalnız zincir adı yazılır; şube adı saklanır ama gösterilmez.
- **Fotoğraf riski:** Wikimedia Commons'ta lisanslı yemek fotoğrafı var ama çoğu amatör çekim (örnek: mercimek çorbası kasesi sönük). Fotoğraf öncelikli tasarımın en büyük görsel riski budur. Seçenekler: Pexels (ücretsiz lisans), Samet'in kendi çektiği fotoğraflar. Plan aşamasında her tarif için en iyi lisanslı fotoğraf seçilir; olmazsa Samet çeker.
- **Tarif:** 15 tane, elle seçilir. Malzeme listesi gerçek tariften alınır (liste bilgidir). Yapılış kendi cümlelerimizle yazılır. Kaynak adı ve linki saklanır.
- **Fotoğraf:** yerel dosya. Lisanslı kaynak (Wikimedia Commons, Pexels) ya da Samet'in kendi fotoğrafı. Yazar, lisans ve kaynak linki veritabanında.
- **Eşleştirme:** elle. Her malzemeye bir varsayılan ürün (`ingredient.product_id`). Her tarif satırına elle `package_count`. Tuz, su, yağ "temel malzeme": fiyatsız.

**Tablolar (3NF):** `app_user`, `recipe`, `ingredient`, `recipe_ingredient` (recipe_id, ingredient_id, quantity, unit, package_count), `store_chain`, `product`, `price_snapshot`, `cart`, `cart_item`, `orders`, `order_item` (sipariş anındaki fiyat kopyalanır).
Ek: view `v_recipe_cost` (tarif başına tahmini toplam), saklı yordam `sp_recipe_cost(recipe_id, chain_id)`, tetikleyici (sipariş kalemi eklenince `orders.total` güncellenir). Hocaların istekleri yoksa bunlar sunum için yeterli güvence olur.

## 8. Mimari

Tek Maven modülü. Java 21, Spring Boot 3.5, Thymeleaf, htmx, MySQL 8, Flyway göçleri. Bekçi'den yalnız yapı, `pom` ayarları, CSP ve servis çalışanı fikri alınır; iş kodu alınmaz. Strict CSP: satır içi stil ve betik yok.

Paketler: `domain` (Recipe, Ingredient, Product, `Money`, `Quantity`, `Unit`), `pricing` (`PriceSource`, `SnapshotPriceSource`, `LivePriceSource`, `CartPricingStrategy`, `CheapestSingleChainStrategy`), `recipe`, `cart`, `order`, `web`, `security`, `config`.

Fiyat hesabı: tarif satırı maliyeti = `package_count` x paket fiyatı. Sepet başına tek market: toplamı en düşük zincir seçilir. Birim dönüşüm tablosu yok.

## 9. Test ve kanıt

- Birim testler: `Money`, stratejiler, `PriceSource` iki uygulama.
- Entegrasyon testi: ayrı veritabanı `sofra_test`, koşudan önce düşürülür, ayrı port. Samet'in çalışan uygulamasına gitmez. Aynı anda iki koşu yok.
- Arayüz kanıtı: `playwright-cli` ekran görüntüsü, 390 px ve 1280 px, açık ve koyu tema. `web-design-guidelines` taraması. Kanıt klasörü `docs/kanit/`.
- Samet her katmanı bir kez sesli anlatır; anlatamadığı katman "bitti" sayılmaz.

## 10. Bitti listesi v1 (donduruldu)

1. Seed SQL: uygulama internetsiz açılır.
2. `PriceSource` arayüzü, snapshot uygulaması, canlı uygulama.
3. Giriş ve kayıt.
4. 15 tarifli Keşfet. Fotoğraflar yerel, lisans kolonu dolu.
5. Tarif sayfası: Türkçe birim, kendi cümlemiz, süre, kaynak linki.
6. Temel malzemeler fiyatsız.
7. Sepete ekle: fiyat, tarih, market. Sepette tek market.
8. Paket satırı görünür.
9. Sepet toplamı, "tahmini" rozeti yalnız toplamda.
10. Sahte ödeme ve "Demo: ödeme alınmaz" notu.
11. Sipariş kaydı (geçmiş ekranı yok).
12. "Fiyatları güncelle" düğmesi, sonucu görünür.
13. Pişirme modu.
14. Çevrimdışı alışveriş listesi.
15. Yüksek kontrast ve büyük yazı modu. Ses ve titreşim geri bildirimi.
16. Pazarlama planı (1 sayfa) ve üç ders için sunum klasörleri.
17. Her ekran için ekran görüntüsü kanıtı.

`docs/SONRA.md`'ye gidenler: "evde var" kutusu, kart üstünde fiyat, sipariş geçmişi, market seçici, favoriler, yorumlar, filtreler, sesle komut.

## 11. Kill kriterleri

1. Snapshot 18.10'a kadar alınamazsa: canlı seçeneği kaldır, kapsamı eldeki veriyle dondur.
2. Dikey dilim 20.10'a kadar ekran görüntüsü vermezse: 8 tarife in.
3. Vize haftasında (26.10-1.11) proje durur. Samet'in ders çalışması Samet'in işidir; proje bunu denetlemez.
4. Bitti listesi 12.11'e kadar kapanmazsa: kapsamı kıs, yeni madde ekleme.

## 12. Çalışma sırası

1. Temel (Opus): şema, Flyway göçleri, iskelet, `PriceSource`, tasarım token'ları.
2. Dikey dilim: bir tarif, seed'den sayfaya, sepete, ekran görüntüsü.
3. Devamı (Sonnet): kalan tarifler, ekranlar, kilit çözümler, ses.
4. Kanıt turu: ekran görüntüleri, `web-design-guidelines`, sunum klasörleri.

## 13. Açık noktalar

- Hoca isterleri ve teslim tarihleri bilinmiyor (Samet: sorun olmaz).
- API kullanım şartları yayımlanmamış.
- **MySQL (karar, 15.10 yoklandı):** Makinede `MySQL80` hizmeti kurulu ama durmuş (elle başlatma). `mysql` komutu PATH'te yok; sunucu `C:\Program Files\MySQL\MySQL Server 8.0\bin` içinde. Bekçi kendi ayrı `mysqld` sürecini `~/.bekci/mysql-data` ile çalıştırıyor (test: 3399). Sofra Bekçi'nin veritabanına dokunmaz: **ayrı veri klasörü `~/.sofra/mysql-data`, ayrı port 3407**, `mysqld --initialize-insecure` ile kurulur. Geliştirme DB'si `sofra`, test DB'si `sofra_test` (aynı sunucu, koşudan önce düşürülür).
- Geist Türkçe harf kapsamı doğrulandı (bölüm 4). Lira işareti yedek fonttan gelir.
- Önizlemedeki fiyatlar gerçek ama tek seferlik: 5 ürün, Migros, 15.10.2026 08:10-08:15. Üretim snapshot'ı ayrı betikle alınır.
