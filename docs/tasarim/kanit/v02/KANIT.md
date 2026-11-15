# v0.2 kanıt tablosu (2026-10-16)

Ölçüm: önizleme 8091 portunda, `sofra_test` veritabanıyla. Ekran: 390 px (telefon) ve 1280 px (dizüstü).
Yatay taşma: tüm sayfalarda `scrollWidth == clientWidth` (390 ve 1280). Testler: 73/73.

## Şikâyet başına önce / sonra

| Samet'in şikâyeti (v0.1) | Sonra (v0.2) | Kanıt |
|---|---|---|
| Yemekler az | 5 tarif: etli ve etsiz kuru fasulye, mercimek çorbası, menemen, şehriyeli pirinç pilavı. Hepsi yemek.com kaynaklı, fiyatlar gerçek. | `kesfet-390.png`, `kesfet-1280.png` |
| Tasarım çok sade, tek renk, tek font | Yön A "Pazar": tente yeşili + saçak, kraft fiyat etiketi, safran düğme, katmanlı zemin, iki yazı tipi (Bricolage Grotesque + Manrope). | `tarif-390.png`, `tarif-1280.png` |
| Kuru fasulye fotoğrafı iğrenç | Yemekler tepeden, arka planı kesilmiş tabakta. Fotoğrafın altında kaynak yazısı yok; atıf "Görseller" sayfasında. | `kesfet-mercimek.png`, `gorseller-390.png` |
| Sepetten ürün çıkmıyor | "Sepetten çıkar" ve "Evde var, çıkar" çalışır; satır kayarak çıkar, toplam yerinde güncellenir. | `sepet-evde-var-sonrasi.png` |
| Kişi sayısı seçilmiyor | −/+ ile 1-12 kişi. Miktar ölçeklenir (2⅔ su bardağı), paket yukarı yuvarlanır, en ucuz market değişebilir (etli fasulye 7 kişide Migros'tan ŞOK'a geçer: Migros'un eti 300 g). | `tarif-telefon-ilk.png`, test `servingsScaleQuantitiesAndPackagesOnTheRecipePage` |
| Sayfa küt, geçiş yok | Aşağıdaki hareket tablosu. | — |
| Skiller kullanılmadı | `ui-ux-pro-max` renk araması çalıştırıldı (yemek uygulaması: sıcak + taze yeşil). `design-taste-frontend` kuralları: tek vurgu kilidi, köşe kuralı, krem/pirinç yasağı, 44 px dokunma alanı. | bu dosya, `sofra.css` başlığı |

## Hareket başına amaç

| Hareket | Ne zaman | Amacı |
|---|---|---|
| Tabak kaydırma: ortadaki büyük, yandakiler küçük ve dönük | Keşfet'te kaydırınca | Hangi yemeğin seçili olduğunu gösterir; tabağı masada çevirme hissi |
| Tabak sayfalar arası kayar (view transition) | Tabağa dokununca | Aynı yemeğe girdiğini gösterir (mekânsal süreklilik) |
| Servis dönüşü | Tarif sayfası açılınca (geçişle gelinmediyse) | Yemek "masaya kondu" |
| Fiyat etiketi sallanır | Kişi sayısı değişince | Fiyatın değiştiğini gösterir |
| Satır kayıp solar | "Evde var, çıkar" ve "Sepetten çıkar" | Neyin çıktığını gösterir |
| Sepet sayacı zıplar | Sepet değişince | Ekleme ve çıkarmanın sonucunu gösterir |
| Adım numarası tike döner | Adıma dokununca | İlerlemeyi gösterir; hepsi bitince "Afiyet olsun!" |

Hareketi azalt ayarı açıkken dönme, geçiş ve animasyonların hepsi kapanır.

## Sesler

Koddan üretilir (Web Audio), dosya yok. Bekçi'deki sesler kopyalanmadı; aynı yöntemle mutfak sesleri yazıldı.
Sepete ekle: kapak tıkı + iki nota. Çıkar: inen yumuşak ton. Kişi −/+: tahta kaşık vuruşu. Adım: küçük zil. Hepsi bitti: kısa arpej. Kaydırma: çok kısa tık.
Üstteki hoparlör düğmesi sesi kapatır; seçim tarayıcıda saklanır. Doğrulama: konsolda hata yok. Sesin kulakla dinlenmesi Samet'te.

## Düzeltme 16.10: fasulye tabakları

Samet: "fasulye biraz daha açılı, tepeden gibi değil".
- Etsiz: gerçek tepeden çekilmiş fotoğraf (File:Kuru_Fasulye...JPG, Miansari66, CC0). `fasulye-kesfet-etsiz-390.png`, `fasulye-tarif-etsiz-390.png`
- Etli: aynı fotoğraf, perspektif düzeltmesi. Uzak kenar yakın kenara göre 0,75 oranında dar kabul edildi ve açıldı (`tools/plate_topdown.py`). `fasulye-kesfet-etli-390.png`, `fasulye-tarif-etli-390.png`
- 73/73 test, 390 px'te yatay taşma yok, konsolda hata yok.
