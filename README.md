# Sofra

Türkçe tarif → market uygulaması. Üç ders için tek proje: Nesne Tabanlı Programlama (Java), Veri Tabanları (MySQL), Programlamada Yeni Eğilimler.
Tabağı seç, kişi sayısını ayarla, malzemelerin gerçek market fiyatını gör, sepete ekle. 58 tarif, 7 kategori (etli, tavuklu, balık, sporcu, tatlı, sağlıklı, vegan). Türkçe ve İngilizce, açık ve koyu tema. Fiyatlar marketfiyati.org.tr verisinden (tarihli anlık görüntü). Tarifler kaynak linkli. Ödeme yok.

## Bir bakışta

```mermaid
flowchart LR
  T[Tarif seç] --> M[Malzeme ve miktar]
  M --> F[Market fiyatı<br/>marketfiyati.org.tr anlık görüntü]
  F --> S[Sepet ve toplam]
```

Veri modeli: [docs/er.md](docs/er.md) (`tools/make_er.py` ile üretilir).

**Durum:** Yerelde çalışır. Ödeme yok. Fotoğraflar lisansı netleşene kadar bu depoda gizli tutulur.

## Uygulama olarak aç (Samet için)

- Masaüstünde **Sofra** kısayoluna çift tıkla. MySQL ve uygulama arka planda açılır, pencere uygulama gibi gelir.
- Kapatmak için **Sofra kapat** kısayolu.
- Veritabanını görmek için MySQL Workbench: sunucu `127.0.0.1`, port `3407`, kullanıcı `sofra`, parola `sofra-dev`, şema `sofra`.

## Yönetim paneli (telefon sunucusu)

- Masaüstündeki **Sofra Panel** kısayolu (ya da `scripts\sofra-panel.bat`). Telefon USB ile bağlı olmalı.
- Satırlar: Telefon (USB), Veritabanı (MariaDB), Site, İnternet yayını. Her birinde Aç/Kapat.
- "Yayına aç": Cloudflare'in hesapsız tüneli. `https://...trycloudflare.com` adresi gelir; "Kopyala" ile arkadaşına gönder. Adres her açılışta değişir. "Yayını kapat" ile site yeniden yalnız bu bilgisayarda kalır.
- "Üyeleri aç": sitede hesap açanların listesi (ad, e-posta, kayıt tarihi, sipariş sayısı). Seçili üye siparişleriyle birlikte silinebilir (onay sorar). Şifreler görünmez.
- Panel telefondaki `~/.sofra/kontrol.sh` betiğini SSH ile çağırır (`durum`, `db-ac`, `db-kapat`, `site-ac`, `site-kapat`, `yayin-ac`, `yayin-kapat`, `uyeler`, `uye-sil <no>`). Deneme için `SOFRA_DB_NAME` ile başka veritabanı verilebilir.
- Kod: `src/main/java/com/sofra/panel/`.

## Masaüstü market otomasyonu (Java Swing, NTP sunumu)

- `scripts\sofra-masaustu.bat` dosyasına çift tıkla. MySQL kapalıysa açılır, sonra pencere gelir.
- Akış: yemek seç → kişi sayısı → istemediğin malzemenin "Al" işaretini kaldır → gram ve fiyat yeniden hesaplanır → "Sepete ekle" → mağaza ya da "En ucuz (mağaza karışık)" seç → "Fişi kaydet" (.txt).
- Sunum notu ve kodda gösterilecek yerler: `docs/sunum/ntp-demo.md`.
- Pencere web sitesiyle aynı Java sınıflarını kullanır: `RecipeRepository`, `SnapshotPriceSource`, `SingleStoreStrategy`, `Money`. Kod: `src/main/java/com/sofra/masaustu/`.
- Spring ve web sunucusu açılmaz. Veritabanı bağlantısı salt okunurdur.
- Başka veritabanı için `SOFRA_DB_URL`, `SOFRA_DB_USER`, `SOFRA_DB_PASSWORD` ortam değişkenlerini ver.

## PWA ve "Nasıl yapıldı" (PYE)

- Site kurulabilir bir PWA: `static/manifest.json`, `static/sw.js`, `static/offline.html`. Service worker yalnız stil, betik ve simgeyi saklar; sayfa ve fiyat saklamaz.
- `/pye` sayfası dersin konularını canlı ekranlara bağlar. Rapor taslağı: `docs/sunum/pye-rapor-taslak.md`.

## "Java nerede?"

Bu bir Java programı. Tarayıcı yalnız ekrandır. Her istekte Java (Spring Boot) veritabanından okur, fiyatı hesaplar ve HTML'i Thymeleaf ile yazar. Tarayıcıda "Sayfa kaynağını görüntüle" deyince görülen HTML, Java'nın o an ürettiği metindir. JavaScript ön yüzü yoktur.

## Çalıştır (geliştirici)

1. MySQL (ilk kez): `powershell -File scripts\mysql-kur.ps1`. Sonraki seferler: `scripts\mysql-baslat.ps1`. Durdur: `scripts\mysql-durdur.ps1`.
2. Derle: `mvn -B -ntp package`
3. Yerelde aç: `java -jar target\sofra-0.2.0-SNAPSHOT.jar` (port 8090; `SOFRA_PORT` ile değişir).
5. Test: `mvn -B -ntp test` (yalnız `sofra_test` veritabanına gider).

## Fiyat verisini yenile

1. `python tools/harvest_prices.py data/snapshot/<tarih>-picks.json`
2. `python tools/make_seed.py data/snapshot/<tarih>-picks.json src/main/resources/db/migration/V<n>__...sql`

## Belgeler

- Tasarım: `docs/superpowers/specs/2026-10-15-sofra-design.md`
- Plan: `docs/superpowers/plans/2026-10-15-sofra-temel-ve-dilim.md`
- Kanıt: `docs/kanit/`, v0.2: `docs/tasarim/kanit/v02/KANIT.md`
- Ölçü dönüşümleri: `docs/olculer.md`
- Ertelenenler ve hata listesi: `docs/SONRA.md`
