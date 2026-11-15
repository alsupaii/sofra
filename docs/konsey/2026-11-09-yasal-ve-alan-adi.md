---
tür: konsey-karari
proje: sofra
tarih: 2026-11-09
---
# Konsey Kararı: Sofra yasal hazırlık ve ücretsiz alan adı

Panel: Sun Tzu, Marcus Aurelius, Feynman (risk üçlüsü, tam mod). Başkan: Opus. Tek sağlayıcı (yalnız Claude).
Bulgu dosyası ve tutanak oturumun geçici klasöründeydi; özet burada.

**Karar:** Önce kodu düzelt, sonra belgeleri yaz, en son alan adını aç. Çekirdek oybirliği (3/3). Kart alanları için eşik aşılmadı; seçim Samet'e bırakıldı.

## Uzlaşı
- Belge, yanlış bir uygulamayı düzeltemez. Önce kod değişir.
- Adres ve telefon saklanmaz. Canlı veritabanı boş başlar; 8090'daki `orders` taşınmaz.
- Kaynağı belirsiz 45 fotoğraf, kaynak kanıtlanana kadar yayına çıkmaz. "Fotoğrafı Samet seçti" yazısı kaldırılır; bu yazı lisans değildir.
- 3 Wikimedia fotoğrafına tam atıf: yazar, lisans bağlantısı, kaynak, "daire şeklinde kırpıldı".
- "Hesabımı sil" eklenir. `sofra-dev` şifresi değişir. MariaDB yalnız localhost. Actuator kapalı.
- Sayfalar: Aydınlatma Metni, Çerez Bilgisi (afiş yok, tüm çerezler işlevsel), Kullanım Koşulları, Kaynaklar ve Atıflar. İletişim yalnız e-posta; ev adresi yok (5651 tanıtıcı bilgi ticari olmayan siteye zorunlu değil). "Hemen kaldırılır" yazılır, saat sözü verilmez.
- Alan adı: önce Tailscale Funnel (`*.ts.net`, TLS telefonda biter). Olmazsa Cloudflare tüneli; o zaman aydınlatma metnine yurt dışı işleyen olarak yazılır. DuckDNS yok.

## Ayrışma (Samet seçecek)
- **A — Kart alanlarını sil** (Aurelius, Feynman): tek "Siparişi simüle et (demo)" düğmesi.
- **B — Yalnız arayüzde tut** (Sun Tzu): "DEMO" etiketli, 4242 ile hazır dolu; sunucu atar, log'a yazmaz.

Oy: A 1,75 · B 0,75 · eşik 2,0 · toplam 3,0 → eşik aşılmadı.

## Kararı bozan koşullar
- 45 fotoğraf Samet'in ya da CC0/CC BY ise (2026-11-16'ya kadar) → tam atıfla yayına alınır.
- Ders ölçütü gerçekçi kart formunu puanlıyorsa (2026-11-16'ya kadar) → B uygulanır.
- Funnel Termux'ta bir günlük testte çalışmazsa (2026-11-23'e kadar) → Cloudflare tüneli.
- Değişiklikten sonra `orders`'ta adres/telefon görülürse (2026-11-20) → yayın durur.

## Doğrulanmayanlar
45 fotoğrafın kaynağı · Tailscale'in Termux'ta çalışması · CGNAT · marketfiyati.org.tr kullanım şartı · okulun ad kullanımına izni · VERBİS eşiği (bugün yeniden bakılmadı) · hiçbir hukuki yorumu avukat kontrol etmedi.
