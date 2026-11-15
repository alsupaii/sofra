# PYE raporu taslağı (ekip için)

Canlı karşılık: sitede altbilgideki **"Nasıl yapıldı"** sayfası (`/pye`). Rapor o sayfayı izler. Her başlık bir ekran görüntüsüyle desteklenir.

## Ekip ve roller (Scrum)
| Kişi | Scrum rolü | Bu projede yaptığı |
|---|---|---|
| Yönetici | Ürün sahibi (Product Owner) | Ne yapılacağına karar verdi, önceliği sıraladı, raporu düzenler. |
| Vibe coder | Geliştirme ekibi | Yapay zekâ ajanını yönetti, testleri çalıştırdı, sürümü kurdu. |
| UI tasarımcısı | Geliştirme ekibi (tasarım) | Ekranları denedi, Gestalt/Mayer örneklerini seçti, ekran görüntülerini hazırlar. |

İsimleri ekip kendisi yazar.

## Sprint kaydı (gerçek tarihler)
| Sprint | Tarih | Çıktı |
|---|---|---|
| 1 | 15.10.2026 | İlk dikey dilim: tarif → malzeme → market fiyatı. |
| 2 | 16-17.10.2026 | Porsiyon modeli (kişi sayısı), tartılan ürünler, 58 tarif. |
| 3 | 18-24.10.2026 | Hesap, sepet, demo sipariş, Türkçe/İngilizce, tema. |
| 4 | 09.11.2026 | Yasal hazırlık: KVKK, çerez, kullanım koşulları, ödeme kaldırıldı. |
| 5 | 10.11.2026 | Telefon sunucusu, Java masaüstü otomasyonu, PWA, "Nasıl yapıldı" sayfası, lisanslı fotoğraflar. |

Not: 1, 2, 4 ve 5. sprint tarihleri karar kaydından. 3. sprintin aralığı yaklaşık; doğrulanmadı.

## Başlıklar (sayfayla aynı sıra)
1. **Modern web: PWA.** `manifest.json`, `sw.js`, çevrimdışı ekranı. Neden fiyat saklanmaz. SPA neden sonraki adım.
2. **İnsan-bilgisayar etkileşimi.** Yakınlık (sepet), benzerlik (tarif kartları), işaretleme (toplam fiyat), gereksizi atma (ödeme formu yok), erişilebilirlik (tema, dil, hareketi azalt).
3. **Üretken yapay zekâ ile programlama.** Ajan kodu yazdı, ekip yönetti, testler denetledi. CLIP ile fotoğraf seçimi ve istem örneği.
4. **Uç bilişim.** Eski telefon sunucu (Termux, Java 21, MariaDB). Aynı Java çekirdeği: web, masaüstü, telefon.

## Ekran görüntüleri (UI tasarımcısı alır)
- `/pye` sayfası (telefon görünümü): `docs/kanit/pye-2026-11-10/`
- Sepet, tarif listesi, tarif sayfası, ayarlar.
- Tarayıcıda "Yükle" düğmesi (bilgisayarda, `localhost` üzerinden).
