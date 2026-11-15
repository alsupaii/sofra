# Ayarlar: dil, tema, kişi sayısı, ses, tanıtım (v0.7)

Samet 17.10: "ekran ayarlar yok, dil yok". Seçimi: İngilizcede **her şey** çevrilir; ek seçenekler koyu tema, varsayılan kişi sayısı, ses, tanıtımı yeniden göster.

## Bitti listesi (dondurma kapısı)

1. Tanıtım: giriş yoksa her açılışta tanıtım (oturum çerezi + `/ac`). **Bitti, 107 test.**
2. `/ayarlar` sayfası: Dil (Türkçe / English), Tema (Sistem / Açık / Koyu), Varsayılan kişi sayısı, Ses (aç/kapat), Tanıtımı yeniden göster.
3. Dil altyapısı: `CookieLocaleResolver` (`sofra_dil`), `messages.properties` (tr) + `messages_en.properties`. Şablonlardaki bütün metin `#{...}`.
4. Java metinleri: `Lang` enum; `Quantity.text(Lang)`, `PricedLine.*Text(Lang)`, `Money.format(Lang)`, `Goal.label(Lang)`, hata mesajları anahtar olur.
5. İçerik: V14 `recipe.title_en`, `recipe.method_text_en`, `ingredient.name_en`; çeviri verisi `tools/en/*.json`, üreteç `tools/make_v14.py`. Depo İngilizcede bu alanları okur.
6. Saklı sipariş metni (Türkçe kaydedilir): gösterimde çevrilir (teslimat saati, paket, malzeme adı, durum).
7. Koyu tema: renkler `:root` jetonu; `[data-theme=koyu]` ve `sistem` için `prefers-color-scheme`.
8. Testler: İngilizce sayfalarda Türkçe harf kalmaz (ürün adları ve marka hariç); ayar çerezleri; birim çevirisi.
9. Kanıt: 390 ve 1280 ekran görüntüsü, TR/EN × açık/koyu. 8090'a yerleştirme.

Market ürün adları ("Carrefour Köftelik Bulgur 1 Kg") mağazanın verisidir, çevrilmez.

## Sonuç (17.10)

1-9 bitti. 115/115 test (LanguageTest 8 yeni). 8090'da V14 uygulandı; yedek `~/.sofra/yedek/sofra-20261017-130419.sql`.
