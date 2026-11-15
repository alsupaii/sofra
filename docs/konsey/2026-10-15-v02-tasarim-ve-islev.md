# Konsey kararı: v0.2 (2026-10-15)

Panel: Rams (1.5×), Torvalds, Watts. Başkan: Opus (tek sağlayıcı). Oylama: 2,625 / 3,5, eşik 2,333, geçti. Güven orta, veto yok.

## Karar
v0.2 iki hatta ilerler. İşlev hemen yapılır. Tasarım, Samet seçtikten sonra yapılır.
- İşlev hattı (şimdi): sepetten silme, porsiyon seçimi, 5 tarif.
- Tat kapısı: 2 gerçekten farklı mock-up. Samet birini seçer. Design-system dosyası seçimden sonra yazılır.
- Fotoğraf kapısı: yemek başına 3 lisanslı aday. Samet seçer.
- Kanıt tablosu: her şikâyet ve her hareket için önce/sonra satırı.
- "Siteyle oynama" talimatıyla yeni istek arasındaki çatışma Samet'e açıkça yazılır.

## Kabul edilen ödünler
- Rams: krem/kahve + Fraunces yasaklı varsayılan; mock-up 3'ten 2'ye.
- Torvalds: "Samet'ten önce ben incelerim" adımı çıkarıldı; skill paletleri de varsayılan.
- Watts: "önce hiçbir şey yapma" fazla katıydı; işlev tata bağlı değil.

## Kill kriterleri
- Samet 18.10'a kadar iki mock-up'ı da reddederse: tek yön seç, canlı sayfada yinele.
- Samet "sen seç" derse: daha cesur mock-up uygulanır.
- Seçilen mock-up'ı Thymeleaf'e taşımak yarım günü geçerse: canlı yinelemeye geç.

## v0.2 donmuş liste
1. Sepetten ürün silme. 2. Porsiyon seçimi (miktar sayı + birim, fiyat ölçeklenir). 3. Tarif 2 → 5. 4. frontend-design, ui-ux-pro-max, taste-skill gerçekten çalıştırılır; 2 mock-up. 5. Seçilen yön: en az 3 renk rolü, katmanlı zemin, görevli geçişler. 6. Fotoğraf kapısı. 7. Kanıt tablosu.

Dışarıda (konsey): ses efektleri, Samet'in kendi fotoğrafları, 5'ten fazla tarif.

## Çözülmemiş sorular
- Samet durağan mock-up'tan karar verebilir mi?
- Porsiyon küçülünce paket bölünemez: fiyat paketle mi, kullanılan miktarla mı gösterilir?

## Azınlık raporu
- Rams/Torvalds: mock-up'ı atla, tek yön kur, canlıda yinele.
- Watts: Samet seçmek değil etkilenmek isteyebilir.

## Uygulamada olan (aynı gün)
- Koordinatör kararı: **ses efektleri v0.2'ye girer.** Samet daha önce "Bekçi'den tek istediğim ses efektleri" demişti; kullanıcının açık isteği konseyin "dışarıda" kararından önce gelir.
- frontend-design eklentisi kuruluydu ama kapalıydı, açıldı. ui-ux-pro-max kaynağı okunarak kuruldu. taste-skill zaten kuruluydu (design-taste-frontend).
- İki yön hazırlandı: A Pazar (açık, tente yeşili, kraft fiyat etiketi; Bricolage Grotesque + Manrope), B Akşam sofrası (koyu pekmez zemini, safran fiyat, lokanta menüsü satırları; Playfair Display + Karla). Dosyalar: `docs/tasarim/yon-a-pazar`, `yon-b-aksam`; kanıt `docs/tasarim/kanit/`.
- Kuru fasulye için 3 lisanslı fotoğraf adayı Samet'e gönderildi.
- Sepetten tarif çıkarma ve "evde var, çıkar" (geri alınabilir) yapıldı; 52/52 test.
