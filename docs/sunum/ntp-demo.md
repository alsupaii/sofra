# NTP sunumu: Sofra Market Otomasyonu (2 dakika)

## Aç
Masaüstündeki **Sofra Otomasyon** kısayoluna çift tıkla (ya da `scripts\sofra-masaustu.bat`). MySQL kapalıysa açılır, sonra pencere gelir.
Görünüm sitenin renkleri ve yemek çizimleriyle: soldaki listede her yemeğin küçük çizimi, üstte seçili yemeğin büyük çizimi. Çizimleri `masaustu/Tema.java` jar içinden okur.

## Göster (sırayla)
1. Soldan bir yemek seç. Örnek: **Etli kuru fasulye**.
2. Kişi sayısını 4'ten 8'e çıkar. "Tarifte" sütunundaki miktarlar iki katına çıkar.
3. **Tereyağı** satırındaki "Al" işaretini kaldır. Toplam düşer (4 kişide 294,58 TL → 194,63 TL).
4. "Sepete ekle"ye bas. İkinci bir yemek seç, onu da ekle. Aynı malzeme iki yemekte varsa tek satır olur.
5. Mağaza listesinden **"En ucuz (mağaza karışık)"** seç. Her malzeme kendi en ucuz mağazasından gelir. "Mağaza" sütununa bak.
6. "Fişi kaydet"e bas. `.txt` fiş oluşur.

## Kodda nereyi gösterirsin (her biri 10 saniye)
| Konu (izlence) | Dosya | Ne söylersin |
|---|---|---|
| Soyut sınıf | `pricing/AbstractPricingStrategy.java` | "Ortak akış burada. `choose` metodu soyut; her alt sınıf kendi kararını verir." |
| Kalıtım, `super`, `@Override` | `pricing/SingleStoreStrategy.java`, `pricing/CheapestPerItemStrategy.java` | "İkisi de üst sınıftan türer. Kurucuda `super(source)` çağırır." |
| `protected` | `AbstractPricingStrategy`: `source`, `cheapest(...)` | "Alt sınıflar görür, dışarısı göremez." |
| Çok biçimlilik | `masaustu/SofraMasaustu.java` | "Listede iki farklı sınıf var. Pencere hepsine `AbstractPricingStrategy` olarak bakar." |
| Arayüz | `pricing/PriceSource.java`, `pricing/CartPricingStrategy.java` | "Fiyat kaynağı değişebilir; strateji onu bilmez." |
| Kapsülleme | `masaustu/ShoppingCart.java`, `domain/Money.java` | "Liste dışarıdan değişmez. Para kuruş olarak gizli tutulur." |
| İstisna | `domain/SofraException.java` → `RecipeNotFoundException`, `ReceiptSaveException` | "Dosya yazılamazsa IOException yakalanır, kendi hatamıza çevrilir." |
| `instanceof` | `masaustu/SofraPencere.java`, `refresh()` | "`result instanceof PricingResult.Priced p`" |
| Koleksiyonlar | `ShoppingCart.lines()` | "`LinkedHashMap.merge` ile aynı malzeme birleşir." |
| Aşırı yükleme | `RecipeRepository.findAll()` / `findAll(Lang)` | "Aynı ad, farklı parametre." |
| `static` | `Money.ZERO`, `Money.ofKurus(...)`, `ReceiptWriter.write(...)` | |
| Test | `src/test/.../CheapestPerItemStrategyTest.java` | "127 otomatik test geçiyor." |

## Sorulursa
- **"Web sitesi de Java mı?"** Evet. Aynı sınıflar web sitesinin arkasında da çalışır. Tarayıcı yalnız ekrandır.
- **"Veritabanı?"** MySQL. Pencere yalnız okur, hiçbir kaydı değiştirmez.
