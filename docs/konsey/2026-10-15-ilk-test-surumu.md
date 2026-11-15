# Konsey kararı: ilk test sürümü (2026-10-15)

Panel: Torvalds (1.5×), Musashi, Feynman. Başkan: Opus (tek sağlayıcı). Oylama: 2,625 / 3,5, eşik 2,333, geçti. Üç üye de "orta" güvende, veto yok.

## Karar
Plan 1'i bitir ve v0.1'i canlıya çıkar. Sepet her zincirin toplamını ayrı gösterir. Görev 2 bitince iskelet yayın (`/health`, tünel üzerinden). Plan 2'nin tamamı v0.1 dışında.

## Kabul edilen ödünler
- Torvalds: zincir başına toplam, iskelet yayın ve altbilgiyi kabul etti.
- Musashi: hata düzeltme zamanını Samet seçer. Kontrast bir kez hesaplandı (en düşük 4,77, AA geçer).
- Feynman: "veri hazır" varsayımını geri çekti. İkinci tarifi tek bir veritabanı sorgusu seçer.

## Kill kriterleri
1. Bir view/procedure/trigger teslim tarihi 1.11'den önceyse ve bu 18.10'a kadar öğrenilirse: DB nesnelerini öne al, yerelde kal.
2. `/health` tünelden 17.10'a kadar açılmazsa: yerel/LAN testine geç.
3. Samet yayın betiği için dar izni 21.10'a kadar vermezse: yerelde test et.
4. Samet yalnız masasından test ederse (21.10'a kadar görülürse): tüneli kaldır, LAN kullan.

## v0.1 içeriği
1. Plan 1 (cila hariç). 2. `/health`. 3. Sepette her zincirin toplamı. 4. Eksik zincir, eksik malzemesiyle. 5. Altbilgi: sürüm ve fiyat tarihi. 6. İkinci tarif zorunlu (gerçek veri ≥2 zincir, yoksa "TEST VERİSİ"). 7. Tek yayın betiği, dar izin, aktif kullanıcı kontrolü, her yeniden başlatmada yeni adres. 8. Samet bir sepeti elle kontrol eder (fark en çok 1 TL). 9. Hatalar hemen `docs/SONRA.md`'ye.

Dışarıda: Plan 2'nin tamamı, ekran görüntüsü töreni, CSS iterasyonu, CSP ayarı.

## Çözülmemiş sorular
- Ders view/procedure/trigger için hangi tarihi istiyor?
- Samet telefondan mı, masasından mı test edecek?
- Tünel kararlı mı? (iskelet yayın gösterir)

## Azınlık raporu
- Musashi: her görevden sonra sürekli yayın.
- Torvalds: canlıya çıkma; yerelde kal, Plan 2 DB nesnelerini yap (ders tarihi erkense).
- Feynman: yalnız yerel/LAN (Samet yalnız masasından test ederse).

## Çeşitlilik
Sağlayıcı 1/5. Üç üye aynı modelden. Yakınsama riski yüksek; kill kriterlerini gerçek veriyle kontrol et.

## Uygulamada olan (aynı gün)
- İkinci tarif gerçek veriyle bulundu: Etsiz kuru fasulye, CarrefourSA 363,65 ₺ / Migros 393,25 ₺.
- Feynman'ın uyardığı yanlış eşleşme gerçekten çıktı (konserve fasulye, hazır yemek); filtre düzeltildi.
- İskelet yayın ayrıca yapılmadı: kod aynı gün bitti, doğrudan v0.1 yayına hazırlandı. Yayın adımı otomatik izin sisteminde durdu; Samet'in dar izni bekleniyor.
