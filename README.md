# Sofra

Tarif seç, malzemelerin market fiyatını gör, sepete ekle.

Sofra; kişi sayısına göre malzeme miktarlarını ölçekleyen, her malzemenin gerçek market fiyatını gösteren ve seçilen tariflerden alışveriş sepeti oluşturan bir web uygulamasıdır. Fiyatlar marketfiyati.org.tr verisinden alınan tarihli anlık görüntülerdir; her tarif kaynak linkiyle birlikte gelir.

## Özellikler

- Tarif listesi ve kategori filtreleri (et, tavuk, balık, sporcu, tatlı, sağlıklı, vegan).
- Kişi sayısına göre miktar ve paket hesabı.
- Zincir bazlı fiyat karşılaştırması ve en uygun seçenek.
- Sepet: birden çok tarifin malzemelerini birleştirir.
- Türkçe ve İngilizce arayüz, açık ve koyu tema.
- Ödeme yoktur; uygulama yalnızca alışveriş listesi üretir.

## Teknoloji

| Katman | Kullanılan |
|---|---|
| Dil ve çatı | Java 21, Spring Boot 3.5 |
| Görünüm | Thymeleaf, sunucu tarafı şablonlar |
| Veri | MySQL 8, Flyway ile şema sürümleme |
| Test | JUnit, Spring Boot test altyapısı (ayrı test veritabanı) |

## Mimari

```mermaid
flowchart LR
  U[Tarayıcı] --> W[Web katmanı<br/>Controller + Thymeleaf]
  W --> S[Servis katmanı<br/>fiyat ve sepet kuralları]
  S --> R[Repository<br/>JPA]
  R --> D[(MySQL)]
  F[Fiyat anlık görüntüsü] --> D
```

Veri modeli: [docs/er.md](docs/er.md). Diyagram `tools/make_er.py` ile şema dosyasından üretilir.

## Çalıştırma

Gereksinimler: JDK 21, Maven 3.9+, MySQL 8.

1. Bir `sofra` veritabanı oluşturun.
2. Yapılandırma dosyasını kopyalayın ve kendi değerlerinizi girin:
   ```
   cp src/main/resources/application.yml.example src/main/resources/application.yml
   ```
   Veritabanı adresi `SOFRA_DB_URL`, parola ve kullanıcı için `application.yml` kullanılır. Uygulama varsayılan olarak `8090` portunda açılır (`SOFRA_PORT`).
3. Uygulamayı başlatın:
   ```
   mvn spring-boot:run
   ```
4. Tarayıcıda `http://localhost:8090` adresini açın.

Flyway, ilk açılışta şemayı ve tohum verisini oluşturur.

## Test

Testler yalnızca ayrı bir test veritabanında çalışır (`sofra_test`). Geliştirme veritabanına dokunmazlar.

```
mvn test
```

## Durum ve sınırlar

- Tamamlanan: tarif listesi, kişi sayısı ölçeklemesi, zincir fiyatları, sepet, Türkçe/İngilizce arayüz, tema.
- Sınırlı: fiyatlar tarihli anlık görüntüdür, canlı değildir.
- Kapsam dışı: ödeme alma ve kargo.
- Lisansı belirsiz fotoğraflar yayında gösterilmez; bu tarifler çizim görseliyle sunulur.

## Lisans ve veri notu

Tarif kaynakları her tarifin altında belirtilir. Fotoğraf kaynak ve lisans bilgisi veritabanındaki `photo_author`, `photo_license` ve `photo_source_url` alanlarında tutulur.
