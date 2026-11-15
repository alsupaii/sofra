"""Toplama filtresinin kontrolü. Çalıştır: python -I tools/test_harvest_filter.py"""
import importlib.util
import pathlib

spec = importlib.util.spec_from_file_location("harvest", pathlib.Path(__file__).with_name("harvest_prices.py"))
harvest = importlib.util.module_from_spec(spec)
spec.loader.exec_module(harvest)  # yalnız tanımları yükler; ağ işi __main__ altında

ok = harvest.accepts
cases = [
    ("dana kuşbaşı", "Uzman Kasap Dana Kuşbaşı 300 Gr", "300 GR", True),
    ("dana kuşbaşı", "Tavuk Kuşbaşı 500 Gr", "500 GR", False),
    ("biber salçası", "Migros Acı Biber Salçası 700 Gr", "700 GR", True),
    ("biber salçası", "Pul Biber 200 Gr", "200 GR", False),
    ("domates salçası", "Tat Domates Salçası 830 Gr", "830 GR", True),
    ("domates salçası", "Domates Kg", "1 KG", False),
    ("tereyağı", "Pınar Tereyağı 125 Gr", "125 GR", True),
    ("tereyağı", "Tereyağlı Kruvasan 250 Gr", "250 GR", False),
    ("kuru fasulye", "Bizim Vatan Haşlanmış Kuru Fasulye 800 Gr", "800 GR", False),
    ("kuru fasulye", "HAZIR KURU FASULYE YEMEĞİ 400 GR", "400 GR", False),
    ("kuru fasulye", "Saban Kuru Fasulye 1 Kg", "1 KG", True),
    ("süt", "İçim Süt 1 Lt", "1 LT", True),
    ("süt", "Çikolatalı Süt 1 Lt", "1 LT", False),
    ("domates", "Domates 1 Kg", "1 KG", True),
    ("domates", "Tat Domates Salçası 830 Gr", "830 GR", False),
    ("domates", "Kokteyl Domates 1 Kg", "1 KG", False),
    ("domates", "Tat Domates Rendesi 685 Gr", "685 GR", False),
    ("patates", "Patates 1 Kg", "1 KG", True),
    ("patates", "Tukaş Dondurulmuş Parmak Patates 1 Kg", "1 KG", False),
    ("patates", "Kızartmalık Patates 1 Kg", "1 KG", False),
    ("havuç", "Havuç 1 Kg", "1 KG", True),
    ("havuç", "Exotic Portakal Havuç Suyu 750 Ml", "750 ML", False),
    ("sivri biber", "Sivri Biber 1 Kg", "1 KG", True),
    ("sivri biber", "Kıl Sivri Biber 1 Kg", "1 KG", False),
    ("yumurta", "Carrefour Gezen Tavuk Yumurta 10 Adet", None, True),
    ("yumurta", "Yumurta M Boy 53-62 Gr 30 Adet", None, True),
    ("yumurta", "Güres Bıldırcın Yumurta 12 Adet", None, False),
    ("kırmızı mercimek", "Saban Kırmızı Mercimek 1 Kg", "1 KG", True),
    ("kırmızı mercimek", "Saban Kırmızı Mercimek 2.5 Kg", "2.5 KG", False),
    ("pirinç", "Reis Osmancık Pirinç 1 Kg", "1 KG", True),
    ("pirinç", "Reis Basmati Pirinç 1 Kg", "1 KG", False),
    ("arpa şehriye", "Filiz Arpa Şehriye 500 Gr", "500 GR", True),
    ("arpa şehriye", "Dola Glutensiz Arpa Şehriye 250 Gr", "250 GR", False),
    # 16.10 toplamasında bulunan yanlış eşleşmeler
    ("tereyağı", "Becel Tereyağı Keyfi Kase Margarin 250 Gr", "250 GR", False),
    ("yumurta", "Kinder Surprise Yumurta 20 Gr", "20 GR", False),
    ("yumurta", "Jimmy Toys Oyuncaklı Yumurta Pembe 25 Gr", "25 GR", False),
    ("pirinç", "Migros Kırık Pirinç 1 Kg", "1 KG", False),
    ("patates", "Superfresh Patates 1 Kg", "1 KG", False),
    ("domates", "Turşuluk Domates 1 Kg", "1 KG", False),
    ("domates", "Atıştırmalık Domates 1 Kg", "1 KG", False),
    ("kuru fasulye", "Kuru Fasulye 10 Adet", None, False),
    # 16.10 (2): tavuk sote, sütlaç, pizza, ramen. Başlıklar gerçek arama sonuçlarından.
    ("tavuk göğüs", "Banvit Piliç Bonfile 1 Kg", "1 KG", True),
    ("tavuk göğüs", "Keskinoğlu Piliç Göğüs Fileto 1 Kg", "1 KG", True),
    ("tavuk göğüs", "Donuk Piliç Acılı Bonfile 700 Gr", "700 GR", False),
    ("tavuk göğüs", "Lezita Açye Izgara Dilimli Piliç Fileto 120 Gr", "120 GR", False),
    ("kapya biber", "Kapya Biber 1 Kg", "1 KG", True),
    ("kapya biber", "Kırmızı Kapya Biber 1 Adet", None, False),
    ("toz şeker", "Türkşeker Toz Şeker 1 Kg", "1 KG", True),
    ("toz şeker", "Balküpü Pudra Şekeri 1 Kg", "1 KG", False),
    ("buğday nişastası", "Migros Buğday Nişastası 250 Gr", "250 GR", True),
    ("buğday nişastası", "Dr. Oetker Mısır Nişastası 400 Gr", "400 GR", False),
    ("un", "Söke Un 1 Kg", "1 KG", True),
    ("un", "Çağ Un Buğday Unu 2 Kg", "2 KG", True),
    ("un", "Söke Esmer Un 1 Kg", "1 KG", False),
    ("un", "Söke Organik Un 1 Kg", "1 KG", False),
    ("un", "Anadolu Tanem Glutensiz Un 1 Kg", "1 KG", False),
    ("maya", "Pakmaya Kuru Maya 100 Gr", "100 GR", True),
    ("maya", "Pakmaya Instant Maya 3 Adet 30 Gr", "30 GR", True),
    ("maya", "Pakmaya Ekşi Maya 30 Gr", "30 GR", False),
    ("maya", "Piyale Yaş Maya 4x42 Gr", "168 GR", False),
    ("domates püresi", "Tat Domates Püresi 200 Gr", "200 GR", True),
    ("domates püresi", "Tat Domates Salçası 830 Gr", "830 GR", False),
    ("rendelenmiş domates", "Merko Gusdo Rendelenmiş Domates 700 Gr", "700 GR", True),
    ("kaşar peyniri", "Sütaş Kaşar Peyniri 500 Gr", "500 GR", True),
    ("kaşar peyniri", "Muratbey Dilimli Kaşar Peyniri 1 Kg", "1 KG", False),
    ("mozarella", "Bahçıvan Rende Mozzarella Peyniri 200 Gr", "200 GR", True),
    ("mozarella", "Dr. Oetker Guseppe Mozzarella Pizza 412 Gr", "412 GR", False),
    ("mozarella", "Bahçıvan Suda Mozzarella 125 Gr", "125 GR", False),
    ("sucuk", "Polonez Sucuk 240 Gr", "240 GR", True),
    ("sucuk", "Erpiliç Piliç Baton Sucuk 300 Gr", "300 GR", False),
    ("sucuk", "Adana Sucuk 1 Kg", "1 KG", False),  # 16.10: CarrefourSA 21,90 ₺, 100 g fiyatı gibi
    ("mısır konservesi", "Migros Mısır Konservesi 340 Gr", "340 GR", True),
    ("mısır konservesi", "Çerezza Dev Baharatlı Domates Soslu Mısır Çerezi 150 Gr", "150 GR", False),
    ("mısır konservesi", "De&co Mısır Koçanı 425 Gr", "425 GR", False),
    ("dilimli zeytin", "Fora Siyah Zeytin Dilimli 160 Gr", "160 GR", True),
    ("dilimli zeytin", "Aybar Zahterli Zeytin Salatası 570 Gr", "570 GR", False),
    ("sarımsak", "Sarımsak 1 Kg", "1 KG", True),
    ("sarımsak", "Bağdat Sarımsak Tozu 70 Gr", "70 GR", False),
    ("sarımsak", "Berrak Sarımsak Turşusu 340 Gr", "340 GR", False),
    ("sarımsak", "Bioblas Botanic Oils Sarımsak Şampuanı 360 Ml", "360 ML", False),
    ("noodle", "Indomie Tavuk Noodle 70 Gr", "70 GR", True),
    ("noodle", "Indomie Bardak Tavuk Noodle 60 Gr", "60 GR", False),
    ("soya sosu", "Migros Soya Sosu 250 Ml", "250 ML", True),
    ("soya sosu", "Soya Filizi 125 Gr", "125 GR", False),
    ("zencefil", "Zencefil 250 Gr", "250 GR", True),
    ("zencefil", "Zencefil Toz 1 Kg", "1 KG", False),
    ("zencefil", "Chefline Asia Beyaz Zencefil Turşusu 190 Gr", "190 GR", False),
    ("yeşil soğan", "Yeşil Soğan Demet 1 Adet", None, True),
    ("susam yağı", "Amoy Susam Yağı 150 Gr", "150 GR", True),
    ("soya filizi", "Soya Filizi 125 Gr", "125 GR", True),
    # 16.10 (3). Başlıklar gerçek arama sonuçlarından.
    ("kültür mantarı", "Kültür Mantarı 400 Gr", "400 GR", True),
    ("kültür mantarı", "Mantar Tabak 300 Gr", "300 GR", True),
    ("kültür mantarı", "Kestane Mantarı 350 Gr", "350 GR", False),
    ("kültür mantarı", "Bizim Vatan Dilimli Mantar 330 Gr", "330 GR", False),
    ("kültür mantarı", "Burcu Dilim Mantar Cam 310 Gr", "310 GR", False),
    ("kavurma", "Emin Kavurma 150 Gr", "150 GR", True),
    ("kavurma", "Haket Kuzu Sac Kavurma 1 Kg", "1 KG", False),
    ("krema", "Sütaş Yemeklik Krema 200 Ml", "200 ML", True),
    ("krema", "Danone Bitkisel Yağlı Krema 200 Ml", "200 ML", False),
    ("krema", "President Ekşi Krema 285 Gr", "285 GR", False),
    ("krema", "İçim Şef Pestolu Krema 200 Ml", "200 ML", False),  # 16.10: BİM en ucuzu buydu
    ("krema", "Gliss Sıvı Saç Kremi 200 Ml", "200 ML", False),
    ("esmer şeker", "Migros Esmer Toz Şeker 500 Gr", "500 GR", True),
    ("esmer şeker", "Irmak Kahverengi Toz Şeker 500 Gr", "500 GR", True),
    ("esmer şeker", "Nar Esmer Küp Şeker 500 Gr", "500 GR", False),
    ("pirzola", "Gedik Piliç But Pirzola 1 Kg", "1 KG", True),
    ("pirzola", "Haket Kuzu Pirzola 1 Kg", "1 KG", False),
    ("pirzola", "Tazem Piliç Soslu Pirzola 1 Kg", "1 KG", False),
    ("pirzola", "Lezita Donuk Piliç Pirzola 1 Kg", "1 KG", False),
    ("but ızgara", "Uzman Kasap Piliç But Izgara 1 Kg", "1 KG", True),
    ("but ızgara", "Banvit Izgara Tava 1 Kg", "1 KG", False),
    ("mor soğan", "Mor Soğan 1 Kg", "1 KG", True),
    ("kabak", "Kabak 1 Kg", "1 KG", True),
    ("kabak", "Sakız Kabak 1 Kg", "1 KG", True),
    ("kabak", "Kabak Çekirdeği 1 Kg", "1 KG", False),
    ("kabak", "Dolmalık Top Kabak 1 Kg", "1 KG", False),
]
packs = [("Yumurta M Boy 53-62 Gr 30 Adet", None, "30 ADET"), ("Pınar Tereyağı 125 Gr", "125 GR", "125 GR")]
for title, label, expected in packs:
    got = harvest.pack_label(title, label)
    if got != expected:
        print(f"HATA: pack_label({title!r}) -> {got!r}, beklenen {expected!r}")
        raise SystemExit(1)
failed = 0
for keyword, title, pack, expected in cases:
    got = ok(keyword, title, pack)
    if got != expected:
        failed += 1
        print(f"HATA: {keyword!r} {title!r} -> {got}, beklenen {expected}")
print(f"{len(cases) - failed}/{len(cases)} geçti")
raise SystemExit(1 if failed else 0)
