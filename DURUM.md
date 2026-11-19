son_güncelleme: 2026-11-19
nerede_kaldık: Sofra artık ders projesi değil, şahsi proje (19.11). İyileştirme döngüsü `loop/sofra` dalında 4 tur sürdü. Tamamlanan işler: "başka mağazadan al" kuralı (konsey 10.11) bitti, toplam ve fiş etiketleri çok mağazayı doğru söylüyor, masaüstü ile web aynı fiyat kuralını kullanıyor, GitHub Actions kuruldu (MySQL servisli). Testler: 167/167 yeşil, hem yerelde hem CI'da. Telefondaki canlı sürüm hâlâ V18; dalda V19 migration var (order_item.chain_id, yalnız ekleme).
sıradaki_adım: Samet'ten karar al: `loop/sofra` dalını main'e birleştir ve telefona yükle (önce mysqldump yedeği al).
blokaj: Kalan işler ürün kararı ister: (1) fiyat anlık görüntüsü 15-16.10 tarihli; yenilenirse bütün toplamlar ve testler değişir. (2) Temel malzemeler (tuz, su, yağ) tasarım gereği fiyatsız; fiyatlanacaksa kural değişir.
kararlar: [[beyin/Kararlar/Kararlar]] › `## iyileştirme-döngüsü hedefi` (2026-11-19)
