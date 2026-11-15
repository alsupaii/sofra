# Sofra: Temel ve Dikey Dilim, Uygulama Planı

> **Ajan için:** ZORUNLU ALT BECERİ: `superpowers:subagent-driven-development` (önerilen) ya da `superpowers:executing-plans`. Adımlar `- [ ]` kutularıyla izlenir.
> **Git notu:** Samet git bilmez ve "commit yalnız istenince" kuralı geçerlidir. Bu planda commit adımı yok. Her görevin sonunda `DURUM.md` güncellenir.
> **Model notu:** Görev 1-7 temeldir (Opus önerilir). Görev 8-9 temelin üstüne kurulur (Sonnet yeter).

**Goal:** Bir tarifin (etli kuru fasulye) gerçek, tarihli market fiyatlarıyla sepete girdiği ve ekran kanıtı alınan çalışan bir dikey dilim.

**Architecture:** Tek Maven modülü. Spring Boot + Thymeleaf + `JdbcTemplate` + Flyway, MySQL 8 (ayrı örnek, port 3407). Fiyat kaynağı `PriceSource` arayüzü arkasında (şimdi yalnız snapshot uygulaması). Sepet fiyatlaması `CartPricingStrategy` arayüzü arkasında (şimdi `CheapestSingleChainStrategy`). Sepet oturumda tutulur; sepet ve sipariş tabloları Plan 2'de gelir.

**Tech Stack:** Java 21, Spring Boot 3.5.16, Thymeleaf, spring-boot-starter-jdbc, Flyway (`flyway-core`, `flyway-mysql`), MySQL 8.0 + `mysql-connector-j`, JUnit 5 + AssertJ, düz CSS (React/Tailwind yok), Playwright CLI (kanıt).

**Spec:** `docs/superpowers/specs/2026-10-15-sofra-design.md` (onaylı). Önizleme (gerçek HTML/CSS): `docs/onizleme/`.

## Kapsam (Plan 1)

Bu planda var: MySQL örneği, şema (7 tablo), `Money` ve alan türleri, iki arayüz + uygulamalar, gerçek snapshot tohumu (etli kuru fasulye, 5 ürün, 7 zincir), Keşfet, Tarif ve Sepet sayfaları (Türkçe, tema, CSP), testler, ekran kanıtı.
Bu planda yok (Plan 2): giriş/kayıt, sahte ödeme ve sipariş kaydı, kalan 14 tarif, canlı güncelle düğmesi, pişirme modu, çevrimdışı liste, yüksek kontrast modu, ses, pazarlama planı, üç ders sunum klasörleri.

## Global Constraints (spec'ten, değişmez)

- Java 21, Spring Boot 3.5.x, MySQL 8, Thymeleaf. Tek Maven modülü. Paket kökü `com.sofra`.
- Strict CSP: satır içi `style` ve `script` yok. Başlık: `default-src 'self'`.
- Ekranda uzun çizgi (em-dash) yok. Kaydırma ipucu yok. Süs noktası yok. Fotoğraf üstüne rozet yok.
- Her fiyatın yanında market adı ve tarih bulunur. "tahmini" rozeti yalnız toplamda.
- Sepet başına tek market (zincir). Ekranda şube adı yazılmaz.
- Veri uydurulmaz: fiyat `data/snapshot/2026-10-15-picks.json` dosyasından, tarif yemek.com kaynağından, fotoğraf lisanslı.
- Testler Samet'in çalışan uygulamasına ya da `sofra` veritabanına gitmez: yalnız `sofra_test`. Bekçi'nin MySQL'ine (3399, `~/.bekci`) dokunulmaz.
- Metinler ASD-STE100 tarzı: kısa cümle, etken çatı. Palet: `--accent #C2410C` (dolgu, üstünde beyaz), Geist yazı tipi, tek şekil ölçeği (hap düğme, 16 px kart).
- Ortam: `JAVA_HOME=C:/Program Files/Eclipse Adoptium/jdk-21.0.11.10-hotspot`, Maven `~/.local/tools/apache-maven-3.9.9/bin`.

## Review Focus (spec'in sustuğu, kullanıcıyı en çok vuracak 5 durum)

1. **Hiçbir market tüm malzemeyi karşılamıyor:** sayfa çökmez; en yakın marketin adı ve eksik malzemeler yazılır. (Görev 5 birim testi, Görev 8 sayfa testi)
2. **Aynı malzeme iki tarifte:** sepette tek satır, büyük paket sayısı geçerli. (Görev 5)
3. **Bilinmeyen tarif adresi:** 404 döner, 500 değil. (Görev 8)
4. **Türkçe harfler veritabanından bozulmadan döner** (ş ı ğ İ Ş: "BİM", "ŞOK", "Soğan"). (Görev 7)
5. **Boş sepet:** Keşfet'e yönlendiren boş durum gösterilir. (Görev 8)

## Dosya yapısı

```
sofra/
  pom.xml
  README.md                                   (Görev 9)
  scripts/mysql-kur.ps1, mysql-baslat.ps1, mysql-durdur.ps1
  tools/harvest_prices.py                     (var)  tools/make_seed.py
  data/snapshot/2026-10-15-picks.json         (var)
  src/main/java/com/sofra/SofraApplication.java
  src/main/java/com/sofra/domain/{Money,StoreChain,Product,Offer,Ingredient,RecipeLine,Recipe}.java
  src/main/java/com/sofra/pricing/{PriceSource,PricedLine,PricingResult,CartPricingStrategy,CheapestSingleChainStrategy,SnapshotPriceSource,PricingConfig}.java
  src/main/java/com/sofra/recipe/RecipeRepository.java
  src/main/java/com/sofra/cart/{CartLines,CartSession}.java
  src/main/java/com/sofra/web/{ExploreController,RecipeController,CartController,SecurityHeadersFilter}.java
  src/main/resources/application.yml
  src/main/resources/db/migration/V1__schema.sql, V2__seed_etli_kuru_fasulye.sql
  src/main/resources/templates/{index,tarif,sepet}.html, fragments/chrome.html
  src/main/resources/static/{css/sofra.css, fonts/*, icons.svg, img/recipes/etli-kuru-fasulye.jpg}
  src/test/java/com/sofra/{IntegrationTest,CleanMigrateConfig}.java
  src/test/java/com/sofra/domain/MoneyTest.java
  src/test/java/com/sofra/pricing/{CheapestSingleChainStrategyTest,PricedLineTest,SnapshotPriceSourceTest}.java
  src/test/java/com/sofra/cart/CartLinesTest.java
  src/test/java/com/sofra/SchemaTest.java
  src/test/java/com/sofra/web/PagesTest.java
  src/test/resources/application-test.yml
```

Komut ön ayarı (her `mvn` komutundan önce, Git Bash):

```bash
export JAVA_HOME="C:/Program Files/Eclipse Adoptium/jdk-21.0.11.10-hotspot"
export PATH="$HOME/.local/tools/apache-maven-3.9.9/bin:$PATH"
cd "/c/Users/samet/OneDrive/Desktop/hersey/blp-2026güz-dersler/sofra"
```

---

### Görev 1: Sofra MySQL örneği (port 3407)

**Files:**
- Create: `scripts/mysql-kur.ps1`, `scripts/mysql-baslat.ps1`, `scripts/mysql-durdur.ps1`

**Interfaces:**
- Produces: `127.0.0.1:3407` üzerinde MySQL 8; veritabanları `sofra`, `sofra_test`; kullanıcı `sofra` / parola `sofra-dev` (yalnız yerel).

- [ ] **Step 1: `scripts/mysql-baslat.ps1` yaz**

```powershell
$ErrorActionPreference = 'Stop'
$bin = 'C:\Program Files\MySQL\MySQL Server 8.0\bin'
$data = Join-Path $HOME '.sofra\mysql-data'
$log = Join-Path $HOME '.sofra\mysqld.log'
if (Get-NetTCPConnection -LocalPort 3407 -State Listen -ErrorAction SilentlyContinue) {
  Write-Output 'Sofra MySQL zaten calisiyor (3407).'
  exit 0
}
Start-Process -FilePath "$bin\mysqld.exe" -ArgumentList @('--no-defaults', "--datadir=$data", '--port=3407', '--bind-address=127.0.0.1', '--mysqlx=OFF', '--console') -WindowStyle Hidden -RedirectStandardError $log
for ($i = 0; $i -lt 40; $i++) {
  Start-Sleep -Milliseconds 500
  if (Get-NetTCPConnection -LocalPort 3407 -State Listen -ErrorAction SilentlyContinue) {
    Write-Output 'Sofra MySQL hazir (3407).'
    exit 0
  }
}
throw "MySQL 20 saniyede acilmadi. Gunluk: $log"
```

- [ ] **Step 2: `scripts/mysql-kur.ps1` yaz**

```powershell
$ErrorActionPreference = 'Stop'
$bin = 'C:\Program Files\MySQL\MySQL Server 8.0\bin'
$root = Join-Path $HOME '.sofra'
$data = Join-Path $root 'mysql-data'
if (Test-Path $data) {
  Write-Output "Veri klasoru zaten var: $data"
  exit 0
}
New-Item -ItemType Directory -Force -Path $root | Out-Null
$p = Start-Process -FilePath "$bin\mysqld.exe" -ArgumentList @('--no-defaults', '--initialize-insecure', "--datadir=$data", '--console') -Wait -PassThru -WindowStyle Hidden -RedirectStandardError (Join-Path $root 'init.log')
if ($p.ExitCode -ne 0) { throw "initialize basarisiz. Gunluk: $root\init.log" }
& "$PSScriptRoot\mysql-baslat.ps1"
$sql = @"
CREATE DATABASE IF NOT EXISTS sofra CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS sofra_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE USER IF NOT EXISTS 'sofra'@'%' IDENTIFIED BY 'sofra-dev';
GRANT ALL PRIVILEGES ON sofra.* TO 'sofra'@'%';
GRANT ALL PRIVILEGES ON sofra_test.* TO 'sofra'@'%';
FLUSH PRIVILEGES;
"@
$sql | & "$bin\mysql.exe" --no-defaults -h 127.0.0.1 -P 3407 -u root
Write-Output 'Sofra MySQL kuruldu: sofra, sofra_test.'
```

- [ ] **Step 3: `scripts/mysql-durdur.ps1` yaz**

```powershell
$bin = 'C:\Program Files\MySQL\MySQL Server 8.0\bin'
& "$bin\mysqladmin.exe" --no-defaults -h 127.0.0.1 -P 3407 -u root shutdown
Write-Output 'Sofra MySQL durduruldu.'
```

- [ ] **Step 4: Kur ve çalıştır**

Run (PowerShell): `powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\mysql-kur.ps1"`
Expected: son satır `Sofra MySQL kuruldu: sofra, sofra_test.`

- [ ] **Step 5: Doğrula**

Run: `"/c/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe" --no-defaults -h 127.0.0.1 -P 3407 -u sofra -psofra-dev -e "SHOW DATABASES;"`
Expected: çıktıda `sofra` ve `sofra_test` var.
Run: `netstat -ano | grep 3399` — Bekçi'nin portu bu işten etkilenmemeli (varsa değişmeden durur).

---

### Görev 2: Maven iskeleti ve şema (V1)

**Files:**
- Create: `pom.xml`, `src/main/java/com/sofra/SofraApplication.java`, `src/main/resources/application.yml`, `src/main/resources/db/migration/V1__schema.sql`
- Create: `src/test/resources/application-test.yml`, `src/test/java/com/sofra/IntegrationTest.java`, `src/test/java/com/sofra/CleanMigrateConfig.java`, `src/test/java/com/sofra/SchemaTest.java`

**Interfaces:**
- Produces: `IntegrationTest` (soyut taban sınıf; `@SpringBootTest @AutoConfigureMockMvc @ActiveProfiles("test")`). Tüm entegrasyon testleri bunu genişletir (tek bağlam paylaşılır). Test başında `sofra_test` temizlenir ve göç edilir.
- Produces: 7 tablo (`store_chain`, `product`, `price_snapshot`, `ingredient`, `ingredient_product`, `recipe`, `recipe_ingredient`).

- [ ] **Step 1: `pom.xml` yaz**

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
  <modelVersion>4.0.0</modelVersion>

  <parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>3.5.16</version>
    <relativePath/>
  </parent>

  <groupId>com.sofra</groupId>
  <artifactId>sofra</artifactId>
  <version>0.1.0-SNAPSHOT</version>
  <name>Sofra</name>

  <properties>
    <java.version>21</java.version>
    <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
  </properties>

  <dependencies>
    <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-web</artifactId></dependency>
    <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-thymeleaf</artifactId></dependency>
    <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-jdbc</artifactId></dependency>
    <dependency><groupId>org.flywaydb</groupId><artifactId>flyway-core</artifactId></dependency>
    <dependency><groupId>org.flywaydb</groupId><artifactId>flyway-mysql</artifactId></dependency>
    <dependency><groupId>com.mysql</groupId><artifactId>mysql-connector-j</artifactId><scope>runtime</scope></dependency>
    <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-test</artifactId><scope>test</scope></dependency>
  </dependencies>

  <build>
    <plugins>
      <plugin>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-maven-plugin</artifactId>
      </plugin>
    </plugins>
  </build>
</project>
```

- [ ] **Step 2: `SofraApplication.java` yaz**

```java
package com.sofra;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class SofraApplication {

    public static void main(String[] args) {
        SpringApplication.run(SofraApplication.class, args);
    }
}
```

- [ ] **Step 3: `application.yml` ve `application-test.yml` yaz**

`src/main/resources/application.yml`:

```yaml
server:
  port: ${SOFRA_PORT:8090}
spring:
  application:
    name: sofra
  datasource:
    url: ${SOFRA_DB_URL:jdbc:mysql://127.0.0.1:3407/sofra?useUnicode=true&characterEncoding=utf8&allowPublicKeyRetrieval=true&useSSL=false}
    username: ${SOFRA_DB_USER:sofra}
    password: ${SOFRA_DB_PASSWORD:sofra-dev}
  flyway:
    locations: classpath:db/migration
```

`src/test/resources/application-test.yml`:

```yaml
spring:
  datasource:
    url: ${SOFRA_TEST_DB_URL:jdbc:mysql://127.0.0.1:3407/sofra_test?useUnicode=true&characterEncoding=utf8&allowPublicKeyRetrieval=true&useSSL=false}
  flyway:
    clean-disabled: false
  thymeleaf:
    cache: false
```

- [ ] **Step 4: `V1__schema.sql` yaz**

```sql
CREATE TABLE store_chain (
  id   TINYINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(20) NOT NULL UNIQUE,
  name VARCHAR(40) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE product (
  id          BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  external_id VARCHAR(40) NOT NULL UNIQUE,
  title       VARCHAR(200) NOT NULL,
  brand       VARCHAR(80) NULL,
  pack_label  VARCHAR(40) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE price_snapshot (
  id              BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  product_id      BIGINT NOT NULL,
  chain_id        TINYINT UNSIGNED NOT NULL,
  depot_name      VARCHAR(120) NOT NULL,
  price_kurus     INT NOT NULL,
  unit_price_text VARCHAR(40) NULL,
  index_time      DATETIME NOT NULL,
  CONSTRAINT chk_price_positive CHECK (price_kurus > 0),
  CONSTRAINT fk_snapshot_product FOREIGN KEY (product_id) REFERENCES product (id),
  CONSTRAINT fk_snapshot_chain FOREIGN KEY (chain_id) REFERENCES store_chain (id),
  INDEX idx_snapshot_lookup (product_id, chain_id, index_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE ingredient (
  id        BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name      VARCHAR(80) NOT NULL UNIQUE,
  is_staple BOOLEAN NOT NULL DEFAULT FALSE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE ingredient_product (
  ingredient_id BIGINT NOT NULL,
  product_id    BIGINT NOT NULL,
  PRIMARY KEY (ingredient_id, product_id),
  CONSTRAINT fk_ip_ingredient FOREIGN KEY (ingredient_id) REFERENCES ingredient (id),
  CONSTRAINT fk_ip_product FOREIGN KEY (product_id) REFERENCES product (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE recipe (
  id               BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  slug             VARCHAR(80) NOT NULL UNIQUE,
  title            VARCHAR(120) NOT NULL,
  cook_minutes     SMALLINT UNSIGNED NOT NULL,
  servings         TINYINT UNSIGNED NOT NULL,
  method_text      TEXT NOT NULL,
  source_name      VARCHAR(60) NOT NULL,
  source_url       VARCHAR(300) NOT NULL,
  photo_file       VARCHAR(120) NOT NULL,
  photo_author     VARCHAR(120) NOT NULL,
  photo_license    VARCHAR(40) NOT NULL,
  photo_source_url VARCHAR(300) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE recipe_ingredient (
  recipe_id     BIGINT NOT NULL,
  ingredient_id BIGINT NOT NULL,
  sort_order    TINYINT UNSIGNED NOT NULL,
  quantity_text VARCHAR(60) NOT NULL,
  usage_note    VARCHAR(80) NOT NULL DEFAULT '',
  package_count TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (recipe_id, ingredient_id),
  CONSTRAINT chk_package_count CHECK (package_count >= 1),
  CONSTRAINT fk_ri_recipe FOREIGN KEY (recipe_id) REFERENCES recipe (id),
  CONSTRAINT fk_ri_ingredient FOREIGN KEY (ingredient_id) REFERENCES ingredient (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
```

- [ ] **Step 5: Test altyapısını yaz**

`src/test/java/com/sofra/IntegrationTest.java`:

```java
package com.sofra;

import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
public abstract class IntegrationTest {
}
```

`src/test/java/com/sofra/CleanMigrateConfig.java`:

```java
package com.sofra;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.flyway.FlywayMigrationStrategy;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

/** Testte veritabanını temizler ve baştan göç eder. Yalnız sofra_test adresine izin verir. */
@Configuration
@Profile("test")
class CleanMigrateConfig {

    @Bean
    FlywayMigrationStrategy cleanThenMigrate(@Value("${spring.datasource.url}") String url) {
        if (!url.contains("/sofra_test")) {
            throw new IllegalStateException("Test yalnız sofra_test veritabanına gider. Adres: " + url);
        }
        return flyway -> {
            flyway.clean();
            flyway.migrate();
        };
    }
}
```

- [ ] **Step 6: Başarısız testi yaz (`SchemaTest`)**

```java
package com.sofra;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;

@Transactional
class SchemaTest extends IntegrationTest {

    @Autowired
    JdbcTemplate jdbc;

    @Test
    void allTablesExist() {
        List<String> names = jdbc.queryForList(
                "SELECT table_name FROM information_schema.tables "
                        + "WHERE table_schema = DATABASE() AND table_name <> 'flyway_schema_history'",
                String.class);
        assertThat(names).containsExactlyInAnyOrder(
                "store_chain", "product", "price_snapshot", "ingredient", "ingredient_product", "recipe",
                "recipe_ingredient");
    }

    @Test
    void zeroPriceIsRejected() {
        jdbc.update("INSERT INTO store_chain (code, name) VALUES ('t', 'Test')");
        jdbc.update("INSERT INTO product (external_id, title, pack_label) VALUES ('T1', 'Test ürün', '1 KG')");
        assertThatThrownBy(() -> jdbc.update(
                "INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, index_time) "
                        + "SELECT p.id, c.id, 'Test şube', 0, NOW() FROM product p, store_chain c "
                        + "WHERE p.external_id = 'T1' AND c.code = 't'"))
                .hasMessageContaining("chk_price_positive");
    }

    @Test
    void zeroPackageCountIsRejected() {
        jdbc.update("INSERT INTO ingredient (name) VALUES ('Test malzeme')");
        jdbc.update("INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, "
                + "photo_file, photo_author, photo_license, photo_source_url) "
                + "VALUES ('t', 'T', 1, 1, 'x', 's', 'u', 'f', 'a', 'l', 'u')");
        assertThatThrownBy(() -> jdbc.update(
                "INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, package_count) "
                        + "SELECT r.id, i.id, 1, '1 adet', 0 FROM recipe r, ingredient i "
                        + "WHERE r.slug = 't' AND i.name = 'Test malzeme'"))
                .hasMessageContaining("chk_package_count");
    }
}
```

- [ ] **Step 7: Testi çalıştır, geçtiğini doğrula**

Run: `mvn -B -ntp test -Dtest=SchemaTest`
Expected: `Tests run: 3, Failures: 0, Errors: 0`. (Bağlantı hatası çıkarsa Görev 1 Step 5'i tekrarla.)

---

### Görev 3: `Money` (TDD)

**Files:**
- Create: `src/main/java/com/sofra/domain/Money.java`
- Test: `src/test/java/com/sofra/domain/MoneyTest.java`

**Interfaces:**
- Produces: `record Money(long kurus) implements Comparable<Money>` ile `static Money ofKurus(long)`, `static Money ofLira(double)`, `Money plus(Money)`, `Money times(int)`, `String format()` (örnek `"677,75 ₺"`), `Money.ZERO`.

- [ ] **Step 1: Başarısız testi yaz**

```java
package com.sofra.domain;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class MoneyTest {

    @Test
    void formatsLiraWithCommaAndSymbol() {
        assertThat(Money.ofKurus(67775).format()).isEqualTo("677,75 ₺");
    }

    @Test
    void padsSingleDigitKurus() {
        assertThat(Money.ofKurus(5).format()).isEqualTo("0,05 ₺");
        assertThat(Money.ofKurus(100).format()).isEqualTo("1,00 ₺");
    }

    @Test
    void groupsThousandsWithDots() {
        assertThat(Money.ofKurus(123456789).format()).isEqualTo("1.234.567,89 ₺");
    }

    @Test
    void ofLiraAvoidsFloatingPointDrift() {
        assertThat(Money.ofLira(82.95).kurus()).isEqualTo(8295);
        assertThat(Money.ofLira(136.9).kurus()).isEqualTo(13690);
    }

    @Test
    void plusAndTimes() {
        assertThat(Money.ofKurus(8295).plus(Money.ofKurus(3495)).kurus()).isEqualTo(11790);
        assertThat(Money.ofKurus(8295).times(3).kurus()).isEqualTo(24885);
    }

    @Test
    void comparesByAmount() {
        assertThat(Money.ofKurus(100)).isLessThan(Money.ofKurus(101));
    }
}
```

- [ ] **Step 2: Çalıştır, başarısız olduğunu doğrula**

Run: `mvn -B -ntp test -Dtest=MoneyTest`
Expected: derleme hatası (`Money` yok).

- [ ] **Step 3: Gerçekle**

```java
package com.sofra.domain;

/** Para tutarı, kuruş cinsinden tam sayı. Ondalık sayı hatası olmaz. */
public record Money(long kurus) implements Comparable<Money> {

    public static final Money ZERO = new Money(0);

    public static Money ofKurus(long kurus) {
        return new Money(kurus);
    }

    public static Money ofLira(double lira) {
        return new Money(Math.round(lira * 100));
    }

    public Money plus(Money other) {
        return new Money(kurus + other.kurus);
    }

    public Money times(int count) {
        return new Money(kurus * count);
    }

    @Override
    public int compareTo(Money other) {
        return Long.compare(kurus, other.kurus);
    }

    /** Türkçe gösterim: binlik nokta, ondalık virgül, sonda ₺. */
    public String format() {
        long abs = Math.abs(kurus);
        long lira = abs / 100;
        long frac = abs % 100;
        return (kurus < 0 ? "-" : "") + groupThousands(lira) + "," + (frac < 10 ? "0" : "") + frac + " ₺";
    }

    private static String groupThousands(long number) {
        String digits = Long.toString(number);
        StringBuilder out = new StringBuilder();
        int count = 0;
        for (int i = digits.length() - 1; i >= 0; i--) {
            out.append(digits.charAt(i));
            if (++count % 3 == 0 && i > 0) {
                out.append('.');
            }
        }
        return out.reverse().toString();
    }
}
```

- [ ] **Step 4: Çalıştır, geçtiğini doğrula**

Run: `mvn -B -ntp test -Dtest=MoneyTest`
Expected: `Tests run: 6, Failures: 0`.

---

### Görev 4: Alan türleri

**Files:**
- Create: `src/main/java/com/sofra/domain/{StoreChain,Product,Offer,Ingredient,RecipeLine,Recipe}.java`
- Test: `src/test/java/com/sofra/domain/ProductTest.java`

**Interfaces:**
- Produces:
  - `record StoreChain(long id, String code, String name)`
  - `record Product(long id, String title, String packLabel)` + `String prettyPack()` (`"400 GR"` → `"400 g"`, `"1 KG"` → `"1 kg"`)
  - `record Offer(long ingredientId, Product product, StoreChain chain, Money price, java.time.LocalDateTime priceTime)`
  - `record Ingredient(long id, String name, boolean staple)`
  - `record RecipeLine(Ingredient ingredient, String quantityText, String usageNote, int packageCount)`
  - `record Recipe(long id, String slug, String title, int cookMinutes, int servings, List<String> steps, String sourceName, String sourceUrl, String photoFile, String photoAuthor, String photoLicense, String photoSourceUrl, List<RecipeLine> lines)`

- [ ] **Step 1: Başarısız testi yaz**

```java
package com.sofra.domain;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class ProductTest {

    @Test
    void prettyPackLowercasesAndShortensGram() {
        assertThat(new Product(1, "x", "400 GR").prettyPack()).isEqualTo("400 g");
        assertThat(new Product(1, "x", "1 KG").prettyPack()).isEqualTo("1 kg");
        assertThat(new Product(1, "x", "700 GR").prettyPack()).isEqualTo("700 g");
    }
}
```

- [ ] **Step 2: Çalıştır, derleme hatasıyla başarısız olduğunu doğrula**

Run: `mvn -B -ntp test -Dtest=ProductTest`
Expected: derleme hatası.

- [ ] **Step 3: Altı dosyayı yaz**

`StoreChain.java`:

```java
package com.sofra.domain;

public record StoreChain(long id, String code, String name) {
}
```

`Product.java`:

```java
package com.sofra.domain;

import java.util.Locale;

public record Product(long id, String title, String packLabel) {

    /** "400 GR" -> "400 g", "1 KG" -> "1 kg". */
    public String prettyPack() {
        return packLabel.toLowerCase(Locale.ROOT).replace("gr", "g");
    }
}
```

`Offer.java`:

```java
package com.sofra.domain;

import java.time.LocalDateTime;

public record Offer(long ingredientId, Product product, StoreChain chain, Money price, LocalDateTime priceTime) {
}
```

`Ingredient.java`:

```java
package com.sofra.domain;

public record Ingredient(long id, String name, boolean staple) {
}
```

`RecipeLine.java`:

```java
package com.sofra.domain;

/** Tarifin bir malzeme satırı. Paket sayısı elle girilir; birim dönüşümü yok. */
public record RecipeLine(Ingredient ingredient, String quantityText, String usageNote, int packageCount) {
}
```

`Recipe.java`:

```java
package com.sofra.domain;

import java.util.List;

public record Recipe(
        long id,
        String slug,
        String title,
        int cookMinutes,
        int servings,
        List<String> steps,
        String sourceName,
        String sourceUrl,
        String photoFile,
        String photoAuthor,
        String photoLicense,
        String photoSourceUrl,
        List<RecipeLine> lines) {
}
```

- [ ] **Step 4: Çalıştır, geçtiğini doğrula**

Run: `mvn -B -ntp test -Dtest=ProductTest`
Expected: `Tests run: 1, Failures: 0`.

---

### Görev 5: Fiyatlama (arayüzler, strateji, sepet birleştirme) (TDD)

**Files:**
- Create: `src/main/java/com/sofra/pricing/{PriceSource,PricedLine,PricingResult,CartPricingStrategy,CheapestSingleChainStrategy}.java`, `src/main/java/com/sofra/cart/CartLines.java`
- Test: `src/test/java/com/sofra/pricing/{CheapestSingleChainStrategyTest,PricedLineTest}.java`, `src/test/java/com/sofra/cart/CartLinesTest.java`

**Interfaces:**
- Consumes: Görev 3-4 türleri.
- Produces:
  - `interface PriceSource { List<Offer> offersFor(long ingredientId); }`
  - `record PricedLine(RecipeLine line, Offer offer, Money lineTotal)` + `String packText()` (örnek `"400 g paket, 2 su bardağı kullanılır"`; paket sayısı 2+ ise `"1 kg paket x2, ..."`)
  - `sealed interface PricingResult` ile `Priced(StoreChain chain, List<PricedLine> lines, Money total, LocalDateTime oldestPriceTime)`, `NoCompleteChain(String closestChainName, List<String> missingIngredientNames)`, `NothingToBuy()`
  - `interface CartPricingStrategy { PricingResult price(List<RecipeLine> lines); }`
  - `final class CheapestSingleChainStrategy implements CartPricingStrategy` (kurucu: `PriceSource`)
  - `final class CartLines { static List<RecipeLine> merge(List<Recipe> recipes) }`

- [ ] **Step 1: Başarısız testleri yaz**

`CheapestSingleChainStrategyTest.java`:

```java
package com.sofra.pricing;

import static org.assertj.core.api.Assertions.assertThat;

import com.sofra.domain.Ingredient;
import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.Product;
import com.sofra.domain.RecipeLine;
import com.sofra.domain.StoreChain;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.Test;

class CheapestSingleChainStrategyTest {

    static final StoreChain MIGROS = new StoreChain(1, "migros", "Migros");
    static final StoreChain SOK = new StoreChain(2, "sok", "ŞOK");
    static final Ingredient BEAN = new Ingredient(10, "Kuru fasulye", false);
    static final Ingredient ONION = new Ingredient(11, "Soğan", false);
    static final Ingredient SALT = new Ingredient(12, "Tuz", true);
    static final LocalDateTime T1 = LocalDateTime.of(2026, 10, 15, 8, 11);
    static final LocalDateTime T2 = LocalDateTime.of(2026, 10, 15, 8, 15);

    /** Bellekte sahte kaynak: ingredientId -> teklifler. */
    static class FakeSource implements PriceSource {
        final List<Offer> all = new ArrayList<>();

        FakeSource offer(Ingredient ing, StoreChain chain, long productId, long kurus, LocalDateTime time) {
            all.add(new Offer(ing.id(), new Product(productId, ing.name() + " " + chain.code(), "1 KG"), chain,
                    Money.ofKurus(kurus), time));
            return this;
        }

        @Override
        public List<Offer> offersFor(long ingredientId) {
            return all.stream().filter(o -> o.ingredientId() == ingredientId).toList();
        }
    }

    static RecipeLine line(Ingredient ing, int packages) {
        return new RecipeLine(ing, "1 adet", "1 adet kullanılır", packages);
    }

    @Test
    void picksCheapestCompleteChain() {
        var source = new FakeSource()
                .offer(BEAN, MIGROS, 1, 8295, T1).offer(ONION, MIGROS, 2, 3495, T2)
                .offer(BEAN, SOK, 3, 4050, T1).offer(ONION, SOK, 4, 3500, T1);
        var result = new CheapestSingleChainStrategy(source).price(List.of(line(BEAN, 1), line(ONION, 1)));

        var priced = (PricingResult.Priced) result;
        assertThat(priced.chain().name()).isEqualTo("ŞOK");
        assertThat(priced.total()).isEqualTo(Money.ofKurus(7550));
        assertThat(priced.oldestPriceTime()).isEqualTo(T1);
    }

    @Test
    void multipliesByPackageCount() {
        var source = new FakeSource().offer(BEAN, MIGROS, 1, 1000, T1);
        var priced = (PricingResult.Priced) new CheapestSingleChainStrategy(source).price(List.of(line(BEAN, 3)));
        assertThat(priced.total()).isEqualTo(Money.ofKurus(3000));
        assertThat(priced.lines().get(0).lineTotal()).isEqualTo(Money.ofKurus(3000));
    }

    @Test
    void chainMissingAnIngredientIsExcluded() {
        var source = new FakeSource()
                .offer(BEAN, MIGROS, 1, 8295, T1).offer(ONION, MIGROS, 2, 3495, T1)
                .offer(BEAN, SOK, 3, 100, T1); // ŞOK çok ucuz ama soğan yok
        var priced = (PricingResult.Priced) new CheapestSingleChainStrategy(source)
                .price(List.of(line(BEAN, 1), line(ONION, 1)));
        assertThat(priced.chain().name()).isEqualTo("Migros");
    }

    @Test
    void picksCheapestProductInsideTheChain() {
        var source = new FakeSource().offer(BEAN, MIGROS, 1, 900, T1).offer(BEAN, MIGROS, 2, 700, T1);
        var priced = (PricingResult.Priced) new CheapestSingleChainStrategy(source).price(List.of(line(BEAN, 1)));
        assertThat(priced.lines().get(0).offer().product().id()).isEqualTo(2);
    }

    @Test
    void staplesAreNotPriced() {
        var source = new FakeSource().offer(BEAN, MIGROS, 1, 1000, T1);
        var priced = (PricingResult.Priced) new CheapestSingleChainStrategy(source)
                .price(List.of(line(BEAN, 1), line(SALT, 1)));
        assertThat(priced.lines()).hasSize(1);
        assertThat(priced.total()).isEqualTo(Money.ofKurus(1000));
    }

    @Test
    void noChainCoversEverythingReportsClosestChainAndMissingNames() {
        var source = new FakeSource()
                .offer(BEAN, MIGROS, 1, 100, T1)
                .offer(BEAN, SOK, 3, 100, T1).offer(ONION, SOK, 4, 100, T1);
        var recipe = List.of(line(BEAN, 1), line(ONION, 1), line(new Ingredient(13, "Kaşar peyniri", false), 1));
        var result = (PricingResult.NoCompleteChain) new CheapestSingleChainStrategy(source).price(recipe);
        assertThat(result.closestChainName()).isEqualTo("ŞOK");
        assertThat(result.missingIngredientNames()).containsExactly("Kaşar peyniri");
    }

    @Test
    void noOffersAtAllReportsAllMissingWithoutChain() {
        var result = (PricingResult.NoCompleteChain) new CheapestSingleChainStrategy(new FakeSource())
                .price(List.of(line(BEAN, 1)));
        assertThat(result.closestChainName()).isNull();
        assertThat(result.missingIngredientNames()).containsExactly("Kuru fasulye");
    }

    @Test
    void onlyStaplesMeansNothingToBuy() {
        var result = new CheapestSingleChainStrategy(new FakeSource()).price(List.of(line(SALT, 1)));
        assertThat(result).isInstanceOf(PricingResult.NothingToBuy.class);
    }

    @Test
    void tieBetweenChainsIsDecidedByLowerChainId() {
        var source = new FakeSource().offer(BEAN, SOK, 3, 500, T1).offer(BEAN, MIGROS, 1, 500, T1);
        var priced = (PricingResult.Priced) new CheapestSingleChainStrategy(source).price(List.of(line(BEAN, 1)));
        assertThat(priced.chain().name()).isEqualTo("Migros");
    }
}
```

`PricedLineTest.java`:

```java
package com.sofra.pricing;

import static org.assertj.core.api.Assertions.assertThat;

import com.sofra.domain.Ingredient;
import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.Product;
import com.sofra.domain.RecipeLine;
import com.sofra.domain.StoreChain;
import java.time.LocalDateTime;
import org.junit.jupiter.api.Test;

class PricedLineTest {

    static PricedLine pricedLine(String pack, String note, int count) {
        var ing = new Ingredient(1, "Kuru fasulye", false);
        var offer = new Offer(1, new Product(1, "Yurt Kuru Fasulye 400 Gr", pack), new StoreChain(1, "migros", "Migros"),
                Money.ofKurus(8295), LocalDateTime.of(2026, 10, 15, 8, 11));
        return new PricedLine(new RecipeLine(ing, "2 su bardağı", note, count), offer, Money.ofKurus(8295).times(count));
    }

    @Test
    void packTextJoinsPackAndUsage() {
        assertThat(pricedLine("400 GR", "2 su bardağı kullanılır", 1).packText())
                .isEqualTo("400 g paket, 2 su bardağı kullanılır");
    }

    @Test
    void packTextShowsMultiplierAboveOne() {
        assertThat(pricedLine("1 KG", "kullanılır", 2).packText()).isEqualTo("1 kg paket x2, kullanılır");
    }

    @Test
    void packTextOmitsEmptyNote() {
        assertThat(pricedLine("1 KG", "", 1).packText()).isEqualTo("1 kg paket");
    }
}
```

`CartLinesTest.java`:

```java
package com.sofra.cart;

import static org.assertj.core.api.Assertions.assertThat;

import com.sofra.domain.Ingredient;
import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import java.util.List;
import org.junit.jupiter.api.Test;

class CartLinesTest {

    static final Ingredient ONION = new Ingredient(11, "Soğan", false);
    static final Ingredient BEAN = new Ingredient(10, "Kuru fasulye", false);

    static Recipe recipe(long id, RecipeLine... lines) {
        return new Recipe(id, "r" + id, "R" + id, 10, 2, List.of("x"), "kaynak", "https://x", "f.jpg", "a", "l", "https://x",
                List.of(lines));
    }

    @Test
    void sameIngredientInTwoRecipesBecomesOneLineWithLargerPackageCount() {
        var a = recipe(1, new RecipeLine(ONION, "2 adet", "2 adet kullanılır", 1));
        var b = recipe(2, new RecipeLine(ONION, "5 adet", "5 adet kullanılır", 2), new RecipeLine(BEAN, "1 kg", "", 1));

        var merged = CartLines.merge(List.of(a, b));

        assertThat(merged).hasSize(2);
        assertThat(merged.get(0).ingredient()).isEqualTo(ONION);
        assertThat(merged.get(0).packageCount()).isEqualTo(2);
        assertThat(merged.get(1).ingredient()).isEqualTo(BEAN);
    }

    @Test
    void emptyListGivesEmptyResult() {
        assertThat(CartLines.merge(List.of())).isEmpty();
    }
}
```

- [ ] **Step 2: Çalıştır, derleme hatasıyla başarısız olduğunu doğrula**

Run: `mvn -B -ntp test -Dtest='CheapestSingleChainStrategyTest,PricedLineTest,CartLinesTest'`
Expected: derleme hatası (`PriceSource` vb. yok).

- [ ] **Step 3: Gerçekle**

`PriceSource.java`:

```java
package com.sofra.pricing;

import com.sofra.domain.Offer;
import java.util.List;

/** Bir malzeme için bugünkü market tekliflerini verir. Snapshot ve canlı uygulamalar bu arayüzü kullanır. */
public interface PriceSource {

    List<Offer> offersFor(long ingredientId);
}
```

`PricedLine.java`:

```java
package com.sofra.pricing;

import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.RecipeLine;

public record PricedLine(RecipeLine line, Offer offer, Money lineTotal) {

    /** Örnek: "400 g paket, 2 su bardağı kullanılır". Gerçek maliyet paket olduğu için paket yazılır. */
    public String packText() {
        int count = line.packageCount();
        String multiplier = count > 1 ? " x" + count : "";
        String note = line.usageNote().isBlank() ? "" : ", " + line.usageNote();
        return offer.product().prettyPack() + " paket" + multiplier + note;
    }
}
```

`PricingResult.java`:

```java
package com.sofra.pricing;

import com.sofra.domain.Money;
import com.sofra.domain.StoreChain;
import java.time.LocalDateTime;
import java.util.List;

public sealed interface PricingResult {

    /** Tek zincirde tüm malzemeler bulundu. */
    record Priced(StoreChain chain, List<PricedLine> lines, Money total, LocalDateTime oldestPriceTime)
            implements PricingResult {
    }

    /** Hiçbir zincir tüm malzemeyi karşılamıyor. closestChainName hiç teklif yoksa null olur. */
    record NoCompleteChain(String closestChainName, List<String> missingIngredientNames) implements PricingResult {
    }

    /** Alınacak malzeme yok (yalnız temel malzeme var). */
    record NothingToBuy() implements PricingResult {
    }
}
```

`CartPricingStrategy.java`:

```java
package com.sofra.pricing;

import com.sofra.domain.RecipeLine;
import java.util.List;

public interface CartPricingStrategy {

    PricingResult price(List<RecipeLine> lines);
}
```

`CheapestSingleChainStrategy.java`:

```java
package com.sofra.pricing;

import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.RecipeLine;
import com.sofra.domain.StoreChain;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

/** Tüm malzemeyi karşılayan zincirler arasından toplamı en düşük olanı seçer. Eşitlikte düşük zincir id'si kazanır. */
public final class CheapestSingleChainStrategy implements CartPricingStrategy {

    private final PriceSource source;

    public CheapestSingleChainStrategy(PriceSource source) {
        this.source = source;
    }

    @Override
    public PricingResult price(List<RecipeLine> lines) {
        List<RecipeLine> toBuy = lines.stream().filter(l -> !l.ingredient().staple()).toList();
        if (toBuy.isEmpty()) {
            return new PricingResult.NothingToBuy();
        }

        Map<Long, List<Offer>> offersByIngredient = new LinkedHashMap<>();
        Map<Long, StoreChain> chains = new TreeMap<>();
        for (RecipeLine line : toBuy) {
            List<Offer> offers = source.offersFor(line.ingredient().id());
            offersByIngredient.put(line.ingredient().id(), offers);
            offers.forEach(o -> chains.putIfAbsent(o.chain().id(), o.chain()));
        }

        PricingResult.Priced best = null;
        PricingResult.NoCompleteChain closest = null;
        for (StoreChain chain : chains.values()) {
            List<PricedLine> priced = new ArrayList<>();
            List<String> missing = new ArrayList<>();
            for (RecipeLine line : toBuy) {
                cheapestIn(chain, offersByIngredient.get(line.ingredient().id()))
                        .ifPresentOrElse(
                                offer -> priced.add(new PricedLine(line, offer, offer.price().times(line.packageCount()))),
                                () -> missing.add(line.ingredient().name()));
            }
            if (missing.isEmpty()) {
                Money total = priced.stream().map(PricedLine::lineTotal).reduce(Money.ZERO, Money::plus);
                LocalDateTime oldest = priced.stream().map(p -> p.offer().priceTime()).min(Comparator.naturalOrder())
                        .orElseThrow();
                if (best == null || total.compareTo(best.total()) < 0) {
                    best = new PricingResult.Priced(chain, List.copyOf(priced), total, oldest);
                }
            } else if (closest == null || missing.size() < closest.missingIngredientNames().size()) {
                closest = new PricingResult.NoCompleteChain(chain.name(), List.copyOf(missing));
            }
        }

        if (best != null) {
            return best;
        }
        if (closest != null) {
            return closest;
        }
        return new PricingResult.NoCompleteChain(null, toBuy.stream().map(l -> l.ingredient().name()).toList());
    }

    private static java.util.Optional<Offer> cheapestIn(StoreChain chain, List<Offer> offers) {
        return offers.stream()
                .filter(o -> o.chain().id() == chain.id())
                .min(Comparator.comparing(Offer::price).thenComparingLong(o -> o.product().id()));
    }
}
```

`CartLines.java`:

```java
package com.sofra.cart;

import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public final class CartLines {

    private CartLines() {
    }

    /** Aynı malzeme birden çok tarifte geçerse tek satır kalır; büyük paket sayısı kazanır. */
    public static List<RecipeLine> merge(List<Recipe> recipes) {
        Map<Long, RecipeLine> byIngredient = new LinkedHashMap<>();
        for (Recipe recipe : recipes) {
            for (RecipeLine line : recipe.lines()) {
                byIngredient.merge(line.ingredient().id(), line,
                        (a, b) -> b.packageCount() > a.packageCount() ? b : a);
            }
        }
        return List.copyOf(byIngredient.values());
    }
}
```

- [ ] **Step 4: Çalıştır, geçtiğini doğrula**

Run: `mvn -B -ntp test -Dtest='CheapestSingleChainStrategyTest,PricedLineTest,CartLinesTest,MoneyTest,ProductTest'`
Expected: `Failures: 0, Errors: 0` (toplam 9 + 3 + 2 + 6 + 1 = 21 test).

---

### Görev 6: Tohum üreteci ve V2 göçü

**Files:**
- Create: `tools/make_seed.py`, `src/main/resources/db/migration/V2__seed_etli_kuru_fasulye.sql` (üretilir), `src/main/resources/static/img/recipes/etli-kuru-fasulye.jpg` (kopya)

**Interfaces:**
- Consumes: `data/snapshot/2026-10-15-picks.json` (`ingredients.<anahtar kelime>[]` içinde `external_id, title, brand, pack_label, chain, depot, price, unit_price, index_time`).
- Produces: göç sonrası tablolar: `store_chain` 6-7 satır, `ingredient` 9 (5 alınacak + 4 temel), `recipe` 1, `recipe_ingredient` 9, `product`/`price_snapshot`/`ingredient_product` picks dosyasındaki satır sayısı kadar.

- [ ] **Step 1: `tools/make_seed.py` yaz**

```python
"""picks.json -> V2__seed_etli_kuru_fasulye.sql. Kullanım: python tools/make_seed.py <picks.json> <çıktı.sql>"""
import json
import sys
from datetime import datetime

SRC, DST = sys.argv[1], sys.argv[2]
data = json.load(open(SRC, encoding="utf-8"))

CHAINS = {"migros": "Migros", "a101": "A101", "bim": "BİM", "carrefour": "CarrefourSA", "hakmar": "Hakmar",
          "sok": "ŞOK", "tarim_kredi": "Tarım Kredi"}
KEYWORD_TO_INGREDIENT = {"kuru fasulye": "Kuru fasulye", "kuru soğan": "Soğan", "dana kuşbaşı": "Dana kuşbaşı",
                         "tereyağı": "Tereyağı", "biber salçası": "Biber salçası"}
STAPLES = ["Sıvı yağ", "Tuz", "Kimyon", "Karabiber"]

RECIPE = {
    "slug": "etli-kuru-fasulye", "title": "Etli kuru fasulye", "cook_minutes": 80, "servings": 6,
    "steps": [
        "Fasulyeyi bir gece önceden suda beklet.",
        "Suyunu süz, fasulyeyi yıka. Yeni suda haşla, suyunu at.",
        "Eti ayrı tencerede haşla. Suyunu sakla, eti ayır.",
        "Tereyağı ile sıvı yağı ısıt, doğranmış soğanı kavur.",
        "Haşlanmış eti ekle, kısaca kavur.",
        "Salçayı ekle, kokusu çıkana kadar kavur. Fasulyeyi ekle, karıştır.",
        "Tuz, kimyon ve karabiberi ekle. Sıcak su ya da sakladığın et suyuyla üstünü kapat.",
        "Kısık ateşte fasulye yumuşayana kadar pişir.",
    ],
    "source_name": "yemek.com", "source_url": "https://www.yemek.com/tarif/etli-kuru-fasulye/",
    "photo_file": "etli-kuru-fasulye.jpg", "photo_author": "E4024", "photo_license": "CC BY-SA 4.0",
    "photo_source_url": "https://commons.wikimedia.org/wiki/File:Etli_kuru_fasulye.jpg",
    # (malzeme, yazılı miktar, kullanım notu)
    "lines": [
        ("Kuru fasulye", "2 su bardağı", "2 su bardağı kullanılır"),
        ("Soğan", "2 adet orta boy", "2 adet kullanılır"),
        ("Dana kuşbaşı", "300 g", "hepsi kullanılır"),
        ("Tereyağı", "1 yemek kaşığı", "1 yemek kaşığı kullanılır"),
        ("Biber salçası", "2 yemek kaşığı", "2 yemek kaşığı kullanılır"),
        ("Sıvı yağ", "2 yemek kaşığı", ""),
        ("Tuz", "1 çay kaşığı", ""),
        ("Kimyon", "1 çay kaşığı", ""),
        ("Karabiber", "1 çay kaşığı", ""),
    ],
}


def q(text):
    return "'" + text.replace("\\", "\\\\").replace("'", "''") + "'"


def kurus(price):
    return round(price * 100)


def timestamp(text):
    return datetime.strptime(text, "%d.%m.%Y %H:%M").strftime("%Y-%m-%d %H:%M:00")


picks = []
for keyword, ingredient in KEYWORD_TO_INGREDIENT.items():
    for item in data["ingredients"][keyword]:
        picks.append((ingredient, item))

used_chains = sorted({item["chain"] for _, item in picks})
out = ["-- Üretildi: tools/make_seed.py. Kaynak: data/snapshot/2026-10-15-picks.json (marketfiyati.org.tr).", ""]

out.append("INSERT INTO store_chain (code, name) VALUES")
out.append(",\n".join(f"  ({q(c)}, {q(CHAINS[c])})" for c in used_chains) + ";")
out.append("")

out.append("INSERT INTO ingredient (name, is_staple) VALUES")
rows = [f"  ({q(i)}, FALSE)" for i in KEYWORD_TO_INGREDIENT.values()] + [f"  ({q(s)}, TRUE)" for s in STAPLES]
out.append(",\n".join(rows) + ";")
out.append("")

seen = {}
for _, item in picks:
    seen.setdefault(item["external_id"], item)
out.append("INSERT INTO product (external_id, title, brand, pack_label) VALUES")
out.append(",\n".join(
    f"  ({q(i['external_id'])}, {q(i['title'])}, {q(i['brand']) if i.get('brand') else 'NULL'}, {q(i['pack_label'])})"
    for i in seen.values()) + ";")
out.append("")

linked = set()
for ingredient, item in picks:
    pair = (ingredient, item["external_id"])
    if pair in linked:  # aynı ürün birden çok zincirde satılırsa tek bağlantı
        continue
    linked.add(pair)
    out.append("INSERT INTO ingredient_product (ingredient_id, product_id) "
               f"SELECT i.id, p.id FROM ingredient i, product p WHERE i.name = {q(ingredient)} "
               f"AND p.external_id = {q(item['external_id'])};")
out.append("")

for _, item in picks:
    out.append("INSERT INTO price_snapshot (product_id, chain_id, depot_name, price_kurus, unit_price_text, index_time) "
               f"SELECT p.id, c.id, {q(item['depot'])}, {kurus(item['price'])}, "
               f"{q(item['unit_price']) if item.get('unit_price') else 'NULL'}, {q(timestamp(item['index_time']))} "
               f"FROM product p, store_chain c WHERE p.external_id = {q(item['external_id'])} AND c.code = {q(item['chain'])};")
out.append("")

r = RECIPE
method = "CONCAT_WS(CHAR(10 USING utf8mb4), " + ", ".join(q(s) for s in r["steps"]) + ")"
out.append("INSERT INTO recipe (slug, title, cook_minutes, servings, method_text, source_name, source_url, "
           "photo_file, photo_author, photo_license, photo_source_url) VALUES "
           f"({q(r['slug'])}, {q(r['title'])}, {r['cook_minutes']}, {r['servings']}, {method}, {q(r['source_name'])}, "
           f"{q(r['source_url'])}, {q(r['photo_file'])}, {q(r['photo_author'])}, {q(r['photo_license'])}, "
           f"{q(r['photo_source_url'])});")
out.append("")
for order, (name, quantity, note) in enumerate(r["lines"], start=1):
    out.append("INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) "
               f"SELECT r.id, i.id, {order}, {q(quantity)}, {q(note)}, 1 FROM recipe r, ingredient i "
               f"WHERE r.slug = {q(r['slug'])} AND i.name = {q(name)};")

open(DST, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
print(f"{len(picks)} teklif, {len(seen)} ürün, {len(used_chains)} zincir -> {DST}")
```

- [ ] **Step 2: Üret ve fotoğrafı kopyala**

Run:
```bash
mkdir -p src/main/resources/db/migration src/main/resources/static/img/recipes
PYTHONIOENCODING=utf-8 python -I tools/make_seed.py data/snapshot/2026-10-15-picks.json src/main/resources/db/migration/V2__seed_etli_kuru_fasulye.sql
cp docs/onizleme/img/kuru-fasulye.jpg src/main/resources/static/img/recipes/etli-kuru-fasulye.jpg
```
Expected: satır `N teklif, M ürün, 7 zincir -> ...` (N ≥ 20; toplam 7 zincir picks dosyasında geçer).

- [ ] **Step 3: Göçü uygulayıp sayıları doğrula** (geçici test; Görev 7'deki kalıcı test bunu kapsayacak)

Run: `mvn -B -ntp test -Dtest=SchemaTest`
Expected: geçer (`allTablesExist` hâlâ 7 tablo; göç V2 hatasız çalıştı).
Run (kontrol): `"/c/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe" --no-defaults -h 127.0.0.1 -P 3407 -u sofra -psofra-dev sofra_test -e "SELECT (SELECT COUNT(*) FROM recipe_ingredient) ri, (SELECT COUNT(*) FROM ingredient) ing, (SELECT COUNT(*) FROM price_snapshot) snap;"`
Expected: `ri=9`, `ing=9`, `snap` = Step 2'deki N. (Test bitince veritabanı doludur; temizlenmez.)

---

### Görev 7: Veri erişimi (`SnapshotPriceSource`, `RecipeRepository`) ve bağlama

**Files:**
- Create: `src/main/java/com/sofra/pricing/SnapshotPriceSource.java`, `src/main/java/com/sofra/pricing/PricingConfig.java`, `src/main/java/com/sofra/recipe/RecipeRepository.java`
- Test: `src/test/java/com/sofra/pricing/SnapshotPriceSourceTest.java`

**Interfaces:**
- Consumes: Görev 2 (`IntegrationTest`), Görev 4-5 türleri, Görev 6 verisi.
- Produces:
  - `@Repository class SnapshotPriceSource implements PriceSource`
  - `@Repository class RecipeRepository { List<Recipe> findAll(); Optional<Recipe> findBySlug(String slug); }`
  - `@Bean CartPricingStrategy` (`CheapestSingleChainStrategy`, snapshot kaynaklı)

- [ ] **Step 1: Başarısız testi yaz**

```java
package com.sofra.pricing;

import static org.assertj.core.api.Assertions.assertThat;

import com.sofra.IntegrationTest;
import com.sofra.cart.CartLines;
import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.Recipe;
import com.sofra.recipe.RecipeRepository;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

class SnapshotPriceSourceTest extends IntegrationTest {

    @Autowired
    RecipeRepository recipes;
    @Autowired
    SnapshotPriceSource source;
    @Autowired
    CartPricingStrategy strategy;

    Recipe beans() {
        return recipes.findBySlug("etli-kuru-fasulye").orElseThrow();
    }

    @Test
    void recipeLoadsWithTurkishCharactersIntact() {
        Recipe r = beans();
        assertThat(r.title()).isEqualTo("Etli kuru fasulye");
        assertThat(r.cookMinutes()).isEqualTo(80);
        assertThat(r.servings()).isEqualTo(6);
        assertThat(r.steps()).hasSize(8);
        assertThat(r.steps().get(0)).isEqualTo("Fasulyeyi bir gece önceden suda beklet.");
        assertThat(r.lines()).hasSize(9);
        assertThat(r.lines().get(1).ingredient().name()).isEqualTo("Soğan");
        assertThat(r.lines().get(8).ingredient().staple()).isTrue();
    }

    @Test
    void offersKeepTurkishChainNames() {
        long beanId = beans().lines().get(0).ingredient().id();
        List<String> chainNames = source.offersFor(beanId).stream().map(o -> o.chain().name()).toList();
        assertThat(chainNames).contains("Migros", "BİM", "ŞOK");
    }

    @Test
    void everyOfferHasPositivePriceAndDate() {
        for (var line : beans().lines()) {
            if (line.ingredient().staple()) {
                continue;
            }
            for (Offer offer : source.offersFor(line.ingredient().id())) {
                assertThat(offer.price().kurus()).isPositive();
                assertThat(offer.priceTime().getYear()).isEqualTo(2026);
            }
        }
    }

    @Test
    void realSnapshotPricesBeansRecipeAtMigros() {
        var result = (PricingResult.Priced) strategy.price(CartLines.merge(List.of(beans())));
        assertThat(result.chain().name()).isEqualTo("Migros");
        assertThat(result.lines()).hasSize(5);
        assertThat(result.total()).isEqualTo(Money.ofKurus(67775));
    }
}
```

- [ ] **Step 2: Çalıştır, derleme hatasıyla başarısız olduğunu doğrula**

Run: `mvn -B -ntp test -Dtest=SnapshotPriceSourceTest`
Expected: derleme hatası (`SnapshotPriceSource`, `RecipeRepository` yok).

- [ ] **Step 3: Gerçekle**

`SnapshotPriceSource.java`:

```java
package com.sofra.pricing;

import com.sofra.domain.Money;
import com.sofra.domain.Offer;
import com.sofra.domain.Product;
import com.sofra.domain.StoreChain;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Veritabanındaki fiyat anlık görüntüsünden teklif verir. İnternet gerekmez. */
@Repository
public class SnapshotPriceSource implements PriceSource {

    private static final String SQL = """
            SELECT p.id AS pid, p.title, p.pack_label, c.id AS cid, c.code, c.name AS cname, s.price_kurus, s.index_time
            FROM ingredient_product ip
            JOIN product p ON p.id = ip.product_id
            JOIN price_snapshot s ON s.product_id = p.id
            JOIN store_chain c ON c.id = s.chain_id
            WHERE ip.ingredient_id = ?
              AND s.index_time = (SELECT MAX(s2.index_time) FROM price_snapshot s2
                                  WHERE s2.product_id = s.product_id AND s2.chain_id = s.chain_id)
            ORDER BY c.id, p.id
            """;

    private final JdbcTemplate jdbc;

    public SnapshotPriceSource(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public List<Offer> offersFor(long ingredientId) {
        return jdbc.query(SQL,
                (rs, n) -> new Offer(
                        ingredientId,
                        new Product(rs.getLong("pid"), rs.getString("title"), rs.getString("pack_label")),
                        new StoreChain(rs.getLong("cid"), rs.getString("code"), rs.getString("cname")),
                        Money.ofKurus(rs.getLong("price_kurus")),
                        rs.getTimestamp("index_time").toLocalDateTime()),
                ingredientId);
    }
}
```

`PricingConfig.java`:

```java
package com.sofra.pricing;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
class PricingConfig {

    @Bean
    CartPricingStrategy cartPricingStrategy(SnapshotPriceSource source) {
        return new CheapestSingleChainStrategy(source);
    }
}
```

`RecipeRepository.java`:

```java
package com.sofra.recipe;

import com.sofra.domain.Ingredient;
import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import java.util.List;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class RecipeRepository {

    private final JdbcTemplate jdbc;

    public RecipeRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<Recipe> findAll() {
        return jdbc.queryForList("SELECT id FROM recipe ORDER BY id", Long.class).stream().map(this::load).toList();
    }

    public Optional<Recipe> findBySlug(String slug) {
        return jdbc.queryForList("SELECT id FROM recipe WHERE slug = ?", Long.class, slug).stream().findFirst()
                .map(this::load);
    }

    private Recipe load(long id) {
        List<RecipeLine> lines = jdbc.query("""
                SELECT i.id, i.name, i.is_staple, ri.quantity_text, ri.usage_note, ri.package_count
                FROM recipe_ingredient ri JOIN ingredient i ON i.id = ri.ingredient_id
                WHERE ri.recipe_id = ? ORDER BY ri.sort_order
                """,
                (rs, n) -> new RecipeLine(
                        new Ingredient(rs.getLong("id"), rs.getString("name"), rs.getBoolean("is_staple")),
                        rs.getString("quantity_text"), rs.getString("usage_note"), rs.getInt("package_count")),
                id);
        return jdbc.queryForObject("SELECT * FROM recipe WHERE id = ?",
                (rs, n) -> new Recipe(
                        rs.getLong("id"), rs.getString("slug"), rs.getString("title"), rs.getInt("cook_minutes"),
                        rs.getInt("servings"), List.of(rs.getString("method_text").split("\n")),
                        rs.getString("source_name"), rs.getString("source_url"), rs.getString("photo_file"),
                        rs.getString("photo_author"), rs.getString("photo_license"), rs.getString("photo_source_url"),
                        lines),
                id);
    }
}
```

- [ ] **Step 4: Çalıştır, geçtiğini doğrula**

Run: `mvn -B -ntp test -Dtest=SnapshotPriceSourceTest`
Expected: `Tests run: 4, Failures: 0`. Başarısız olursa: `realSnapshotPricesBeansRecipeAtMigros` toplamı `67775` değilse `data/snapshot/2026-10-15-picks.json` içindeki Migros fiyatlarını kontrol et (beklenen 82,95 + 34,95 + 325,00 + 136,90 + 97,95).

---

### Görev 8: Web katmanı (CSP, sepet oturumu, 3 sayfa) ve sayfa testleri

**Files:**
- Create: `src/main/java/com/sofra/web/{SecurityHeadersFilter,ExploreController,RecipeController,CartController}.java`, `src/main/java/com/sofra/cart/CartSession.java`
- Create: `src/main/resources/templates/{index,tarif,sepet}.html`, `src/main/resources/templates/fragments/chrome.html`
- Create (kopya + ek): `src/main/resources/static/css/sofra.css`, `static/fonts/*`, `static/icons.svg`
- Test: `src/test/java/com/sofra/web/PagesTest.java`

**Interfaces:**
- Consumes: `RecipeRepository`, `CartPricingStrategy`, `CartLines`, `PricingResult`, `PricedLine`.
- Produces: `GET /`, `GET /tarif/{slug}`, `POST /sepet/ekle/{slug}` (yönlendirir `/sepet`), `GET /sepet`.

- [ ] **Step 1: Statik dosyaları önizlemeden kopyala**

Run:
```bash
S=src/main/resources/static
mkdir -p $S/css $S/fonts
cp docs/onizleme/css/sofra.css $S/css/sofra.css
cp docs/onizleme/fonts/geist-latin-wght-normal.woff2 docs/onizleme/fonts/geist-latin-ext-wght-normal.woff2 docs/onizleme/fonts/OFL-Geist.txt $S/fonts/
cp docs/onizleme/icons.svg $S/icons.svg
cat >> $S/css/sofra.css <<'EOF'

/* Satır içi stil yerine sınıflar (CSP) */
.narrow { max-width: 640px; }
.intro--flush { padding-bottom: 12px; }
.stack--flush { gap: 10px; padding: 0; }
.stack--12 { gap: 12px; padding: 0; }
.note--pad { padding-bottom: 20px; }
.empty { padding: 32px 0; display: grid; gap: 16px; justify-items: start; }
.warn { padding: 12px 16px; border-radius: var(--radius-field); box-shadow: inset 0 0 0 2px var(--danger); }
EOF
```

- [ ] **Step 2: Başarısız sayfa testlerini yaz (`PagesTest`)**

```java
package com.sofra.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.sofra.IntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

@Transactional
class PagesTest extends IntegrationTest {

    @Autowired
    MockMvc mvc;
    @Autowired
    JdbcTemplate jdbc;

    @Test
    void exploreListsTheRecipeWithPhotoAndMeta() throws Exception {
        mvc.perform(get("/")).andExpect(status().isOk())
                .andExpect(content().string(containsString("Etli kuru fasulye")))
                .andExpect(content().string(containsString("80 dk")))
                .andExpect(content().string(containsString("6 kişilik")))
                .andExpect(content().string(containsString("/img/recipes/etli-kuru-fasulye.jpg")));
    }

    @Test
    void recipePageShowsSourceCreditAndTwoIngredientGroups() throws Exception {
        mvc.perform(get("/tarif/etli-kuru-fasulye")).andExpect(status().isOk())
                .andExpect(content().string(containsString("Alışveriş listesi")))
                .andExpect(content().string(containsString("Evde olması beklenenler")))
                .andExpect(content().string(containsString("Biber salçası")))
                .andExpect(content().string(containsString("Kaynak: yemek.com")))
                .andExpect(content().string(containsString("https://www.yemek.com/tarif/etli-kuru-fasulye/")))
                .andExpect(content().string(containsString("E4024")))
                .andExpect(content().string(containsString("CC BY-SA 4.0")));
    }

    @Test
    void unknownRecipeIs404() throws Exception {
        mvc.perform(get("/tarif/yok-boyle-bir-tarif")).andExpect(status().isNotFound());
    }

    @Test
    void emptyCartShowsEmptyStateWithLinkToExplore() throws Exception {
        mvc.perform(get("/sepet")).andExpect(status().isOk())
                .andExpect(content().string(containsString("Sepetin boş")))
                .andExpect(content().string(containsString("href=\"/\"")));
    }

    @Test
    void cartShowsRealMigrosTotalWithDateAndEstimateBadge() throws Exception {
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session)).andExpect(redirectedUrl("/sepet"));
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session)); // ikinci ekleme aynı sonucu verir

        mvc.perform(get("/sepet").session(session)).andExpect(status().isOk())
                .andExpect(content().string(containsString("Migros")))
                .andExpect(content().string(containsString("677,75 ₺")))
                .andExpect(content().string(containsString("tahmini")))
                .andExpect(content().string(containsString("15.10.2026")))
                .andExpect(content().string(containsString("400 g paket, 2 su bardağı kullanılır")))
                .andExpect(content().string(containsString("marketfiyati.org.tr")));
    }

    @Test
    void cartWithUnavailableIngredientNamesClosestChainAndMissingItem() throws Exception {
        jdbc.update("INSERT INTO ingredient (name, is_staple) VALUES ('Kaşar peyniri', FALSE)");
        jdbc.update("INSERT INTO recipe_ingredient (recipe_id, ingredient_id, sort_order, quantity_text, usage_note, package_count) "
                + "SELECT r.id, i.id, 20, '100 g', '', 1 FROM recipe r, ingredient i "
                + "WHERE r.slug = 'etli-kuru-fasulye' AND i.name = 'Kaşar peyniri'");
        MockHttpSession session = new MockHttpSession();
        mvc.perform(post("/sepet/ekle/etli-kuru-fasulye").session(session));

        mvc.perform(get("/sepet").session(session)).andExpect(status().isOk())
                .andExpect(content().string(containsString("Kaşar peyniri")))
                .andExpect(content().string(containsString("tüm malzemeyi")));
    }

    @Test
    void addingUnknownRecipeIs404() throws Exception {
        mvc.perform(post("/sepet/ekle/yok")).andExpect(status().isNotFound());
    }

    @Test
    void strictSecurityHeadersAreSent() throws Exception {
        mvc.perform(get("/")).andExpect(header().string("Content-Security-Policy", containsString("default-src 'self'")))
                .andExpect(header().string("X-Content-Type-Options", "nosniff"));
    }

    @Test
    void pagesContainNoInlineStyleOrScript() throws Exception {
        for (String url : new String[] {"/", "/tarif/etli-kuru-fasulye", "/sepet"}) {
            String html = mvc.perform(get(url)).andReturn().getResponse().getContentAsString();
            assertThat(html).doesNotContain(" style=").doesNotContain("<script").doesNotContain("—");
        }
    }
}
```

- [ ] **Step 3: Çalıştır, başarısız olduğunu doğrula**

Run: `mvn -B -ntp test -Dtest=PagesTest`
Expected: testler 404 ile ya da hatayla başarısız (denetleyiciler yok).

- [ ] **Step 4: Java sınıflarını yaz**

`SecurityHeadersFilter.java`:

```java
package com.sofra.web;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/** Sıkı içerik güvenlik politikası: satır içi stil ve betik yok. */
@Component
public class SecurityHeadersFilter extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        response.setHeader("Content-Security-Policy",
                "default-src 'self'; img-src 'self' data:; object-src 'none'; frame-ancestors 'none'; base-uri 'self'");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("Referrer-Policy", "same-origin");
        chain.doFilter(request, response);
    }
}
```

`CartSession.java`:

```java
package com.sofra.cart;

import java.io.Serializable;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import org.springframework.stereotype.Component;
import org.springframework.web.context.annotation.SessionScope;

/** Oturumdaki sepet: tarif adresleri. Aynı tarif iki kez eklenmez. */
@Component
@SessionScope
public class CartSession implements Serializable {

    private final Set<String> slugs = new LinkedHashSet<>();

    public void add(String slug) {
        slugs.add(slug);
    }

    public List<String> slugs() {
        return List.copyOf(slugs);
    }
}
```

`ExploreController.java`:

```java
package com.sofra.web;

import com.sofra.recipe.RecipeRepository;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class ExploreController {

    private final RecipeRepository recipes;

    public ExploreController(RecipeRepository recipes) {
        this.recipes = recipes;
    }

    @GetMapping("/")
    public String index(Model model) {
        model.addAttribute("recipes", recipes.findAll());
        return "index";
    }
}
```

`RecipeController.java`:

```java
package com.sofra.web;

import com.sofra.domain.Recipe;
import com.sofra.domain.RecipeLine;
import com.sofra.recipe.RecipeRepository;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.server.ResponseStatusException;

@Controller
public class RecipeController {

    private final RecipeRepository recipes;

    public RecipeController(RecipeRepository recipes) {
        this.recipes = recipes;
    }

    @GetMapping("/tarif/{slug}")
    public String recipe(@PathVariable String slug, Model model) {
        Recipe recipe = recipes.findBySlug(slug).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        List<RecipeLine> shopping = recipe.lines().stream().filter(l -> !l.ingredient().staple()).toList();
        List<RecipeLine> pantry = recipe.lines().stream().filter(l -> l.ingredient().staple()).toList();
        model.addAttribute("recipe", recipe);
        model.addAttribute("shopping", shopping);
        model.addAttribute("pantry", pantry);
        return "tarif";
    }
}
```

`CartController.java`:

```java
package com.sofra.web;

import com.sofra.cart.CartLines;
import com.sofra.cart.CartSession;
import com.sofra.domain.Recipe;
import com.sofra.pricing.CartPricingStrategy;
import com.sofra.pricing.PricingResult;
import com.sofra.recipe.RecipeRepository;
import java.time.format.DateTimeFormatter;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.server.ResponseStatusException;

@Controller
public class CartController {

    private static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("dd.MM.yyyy");

    private final RecipeRepository recipes;
    private final CartSession cart;
    private final CartPricingStrategy strategy;

    public CartController(RecipeRepository recipes, CartSession cart, CartPricingStrategy strategy) {
        this.recipes = recipes;
        this.cart = cart;
        this.strategy = strategy;
    }

    @PostMapping("/sepet/ekle/{slug}")
    public String add(@PathVariable String slug) {
        recipes.findBySlug(slug).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        cart.add(slug);
        return "redirect:/sepet";
    }

    @GetMapping("/sepet")
    public String show(Model model) {
        List<Recipe> inCart = cart.slugs().stream().map(recipes::findBySlug).flatMap(java.util.Optional::stream).toList();
        if (inCart.isEmpty()) {
            model.addAttribute("empty", true);
            return "sepet";
        }
        model.addAttribute("recipes", inCart);
        PricingResult result = strategy.price(CartLines.merge(inCart));
        switch (result) {
            case PricingResult.Priced priced -> {
                model.addAttribute("priced", priced);
                model.addAttribute("priceDate", priced.oldestPriceTime().format(DATE));
            }
            case PricingResult.NoCompleteChain none -> model.addAttribute("noComplete", none);
            case PricingResult.NothingToBuy ignored -> model.addAttribute("empty", true);
        }
        return "sepet";
    }
}
```

- [ ] **Step 5: Şablonları yaz**

`templates/fragments/chrome.html`:

```html
<!doctype html>
<html lang="tr" xmlns:th="http://www.thymeleaf.org">
<head th:fragment="head(title)">
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title th:text="'Sofra: ' + ${title}">Sofra</title>
  <link rel="stylesheet" th:href="@{/css/sofra.css}">
</head>
<body>
<header class="top" th:fragment="topbar(active)">
  <div class="wrap">
    <a class="brand" th:href="@{/}">Sofra<b>.</b></a>
    <nav class="topnav" aria-label="Ana gezinti">
      <a th:href="@{/}" th:attr="aria-current=${active == 'kesfet' ? 'page' : null}">Keşfet</a>
      <a th:href="@{/}">Tarifler</a>
      <a th:href="@{/sepet}" th:attr="aria-current=${active == 'sepet' ? 'page' : null}">Sepet</a>
      <a th:href="@{/}">Profil</a>
    </nav>
  </div>
</header>
<nav class="tabs" aria-label="Alt gezinti" th:fragment="tabs(active)">
  <a th:href="@{/}" th:attr="aria-current=${active == 'kesfet' ? 'page' : null}"><svg class="icon"><use href="/icons.svg#compass"/></svg>Keşfet</a>
  <a th:href="@{/}"><svg class="icon"><use href="/icons.svg#cooking-pot"/></svg>Tarifler</a>
  <a th:href="@{/sepet}" th:attr="aria-current=${active == 'sepet' ? 'page' : null}"><svg class="icon"><use href="/icons.svg#shopping-cart-simple"/></svg>Sepet</a>
  <a th:href="@{/}"><svg class="icon"><use href="/icons.svg#user"/></svg>Profil</a>
</nav>
</body>
</html>
```

`templates/index.html`:

```html
<!doctype html>
<html lang="tr" xmlns:th="http://www.thymeleaf.org">
<head th:replace="~{fragments/chrome :: head('Keşfet')}"></head>
<body>
<header th:replace="~{fragments/chrome :: topbar('kesfet')}"></header>

<main class="wrap">
  <section class="intro">
    <h1>Bu akşam ne pişirsek?</h1>
    <p>Tarifi seç, malzemelerin bugünkü market fiyatını gör.</p>
  </section>

  <section class="grid" aria-label="Tarifler" th:if="${!recipes.isEmpty()}">
    <a th:each="r, st : ${recipes}" class="card" th:classappend="${st.first} ? 'card--lead'"
       th:href="@{/tarif/{slug}(slug=${r.slug()})}">
      <img th:src="@{/img/recipes/{file}(file=${r.photoFile()})}" th:alt="${r.title()}" width="960" height="720">
      <div class="card__body">
        <h2 th:text="${r.title()}">Tarif adı</h2>
        <div class="meta">
          <span><svg class="icon"><use href="/icons.svg#clock"/></svg><span th:text="${r.cookMinutes()} + ' dk'">80 dk</span></span>
          <span><svg class="icon"><use href="/icons.svg#users"/></svg><span th:text="${r.servings()} + ' kişilik'">6 kişilik</span></span>
        </div>
      </div>
    </a>
  </section>

  <section class="empty" th:if="${recipes.isEmpty()}">
    <h2>Henüz tarif yok.</h2>
    <p class="muted">Tarifler eklenince burada görünür.</p>
  </section>
</main>

<nav th:replace="~{fragments/chrome :: tabs('kesfet')}"></nav>
</body>
</html>
```

`templates/tarif.html`:

```html
<!doctype html>
<html lang="tr" xmlns:th="http://www.thymeleaf.org">
<head th:replace="~{fragments/chrome :: head(${recipe.title()})}"></head>
<body>
<header th:replace="~{fragments/chrome :: topbar('kesfet')}"></header>

<main class="wrap">
  <a class="back" th:href="@{/}"><svg class="icon"><use href="/icons.svg#arrow-left"/></svg>Tüm tarifler</a>
  <div class="two">
    <div>
      <img class="hero-photo" th:src="@{/img/recipes/{file}(file=${recipe.photoFile()})}" th:alt="${recipe.title()}" width="960" height="720">
      <p class="credit">Fotoğraf: <a th:href="${recipe.photoSourceUrl()}"><span th:text="${recipe.photoAuthor()}">Yazar</span>, <span th:text="${recipe.photoLicense()}">Lisans</span>, Wikimedia Commons</a></p>
    </div>
    <div class="stack">
      <div class="stack stack--flush">
        <h1 th:text="${recipe.title()}">Tarif adı</h1>
        <div class="meta">
          <span><svg class="icon"><use href="/icons.svg#clock"/></svg><span th:text="${recipe.cookMinutes()} + ' dk'">80 dk</span></span>
          <span><svg class="icon"><use href="/icons.svg#users"/></svg><span th:text="${recipe.servings()} + ' kişilik'">6 kişilik</span></span>
        </div>
      </div>

      <section>
        <h2>Alışveriş listesi</h2>
        <ul class="list">
          <li th:each="l : ${shopping}"><span th:text="${l.ingredient().name()}">Malzeme</span><span class="qty" th:text="${l.quantityText()}">1 adet</span></li>
        </ul>
      </section>

      <section th:if="${!pantry.isEmpty()}">
        <h2>Evde olması beklenenler</h2>
        <ul class="list">
          <li th:each="l : ${pantry}"><span th:text="${l.ingredient().name()}">Malzeme</span><span class="qty" th:text="${l.quantityText()}">1 adet</span></li>
        </ul>
      </section>

      <form class="cta-bar" method="post" th:action="@{/sepet/ekle/{slug}(slug=${recipe.slug()})}">
        <button class="btn btn--block" type="submit"><svg class="icon"><use href="/icons.svg#plus"/></svg>Malzemeleri sepete ekle</button>
      </form>
    </div>
  </div>

  <section class="stack">
    <h2>Yapılışı</h2>
    <ol class="steps">
      <li th:each="s : ${recipe.steps()}" th:text="${s}">Adım</li>
    </ol>
    <div class="stack stack--12">
      <a class="source" th:href="${recipe.sourceUrl()}"><svg class="icon"><use href="/icons.svg#link-simple"/></svg><span th:text="'Kaynak: ' + ${recipe.sourceName()} + ', orijinal tarif'">Kaynak: yemek.com, orijinal tarif</span></a>
    </div>
  </section>
</main>

<nav th:replace="~{fragments/chrome :: tabs('kesfet')}"></nav>
</body>
</html>
```

`templates/sepet.html`:

```html
<!doctype html>
<html lang="tr" xmlns:th="http://www.thymeleaf.org">
<head th:replace="~{fragments/chrome :: head('Sepet')}"></head>
<body>
<header th:replace="~{fragments/chrome :: topbar('sepet')}"></header>

<main class="wrap narrow">

  <section class="empty" th:if="${empty}">
    <h1>Sepetin boş</h1>
    <p class="muted">Bir tarif seç, malzemeleri buraya ekle.</p>
    <a class="btn" th:href="@{/}">Tariflere bak</a>
  </section>

  <th:block th:if="${priced}">
    <section class="intro intro--flush">
      <h1>Sepetin <span th:text="${priced.chain().name()}">Migros</span>'ta</h1>
      <p><span th:text="${priced.lines().size()}">5</span> ürün. Fiyatlar <span th:text="${priceDate}">15.10.2026</span> tarihli.</p>
    </section>

    <ul class="list basket">
      <li th:each="pl : ${priced.lines()}">
        <div>
          <div class="name" th:text="${pl.offer().product().title()}">Ürün</div>
          <div class="pack" th:text="${pl.packText()}">400 g paket</div>
        </div>
        <span class="price" th:text="${pl.lineTotal().format()}">0,00 ₺</span>
      </li>
    </ul>

    <div class="total"><span>Toplam <span class="badge">tahmini</span></span><span class="price" th:text="${priced.total().format()}">0,00 ₺</span></div>
    <p class="note note--pad">Fiyatlar marketfiyati.org.tr verisinden, <span th:text="${priceDate}">15.10.2026</span>. Güncel olmayabilir.</p>
  </th:block>

  <th:block th:if="${noComplete}">
    <section class="intro intro--flush">
      <h1>Tek markette bulunamadı</h1>
      <p class="warn">
        <span th:if="${noComplete.closestChainName() != null}">Hiçbir market tüm malzemeyi karşılamıyor. En yakın market <span th:text="${noComplete.closestChainName()}">Migros</span>.</span>
        <span th:if="${noComplete.closestChainName() == null}">Bu malzemeler için fiyat bulunamadı.</span>
        Eksik: <span th:text="${#strings.listJoin(noComplete.missingIngredientNames(), ', ')}">Malzeme</span>.
      </p>
    </section>
    <a class="btn" th:href="@{/}">Tariflere dön</a>
  </th:block>
</main>

<nav th:replace="~{fragments/chrome :: tabs('sepet')}"></nav>
</body>
</html>
```

- [ ] **Step 6: Çalıştır, geçtiğini doğrula**

Run: `mvn -B -ntp test -Dtest=PagesTest`
Expected: `Tests run: 9, Failures: 0`. Olası sorun: `th:attr` ile `aria-current` boş kalırsa Thymeleaf sürümünde `null` özniteliği kaldırır; sorun çıkarsa `th:attr="aria-current=${active == 'kesfet'} ? 'page'"` biçimine geç.

- [ ] **Step 7: Tüm paketi çalıştır**

Run: `mvn -B -ntp test`
Expected: tüm testler geçer (SchemaTest 3, MoneyTest 6, ProductTest 1, strateji 9, PricedLine 3, CartLines 2, SnapshotPriceSource 4, PagesTest 9 = 37).

---

### Görev 9: Çalıştır, kanıt al, belgele

**Files:**
- Create: `README.md`, `docs/SONRA.md`, `docs/kanit/dilim-2026-10-15/*.png`, `docs/kanit/dilim-2026-10-15/web-design-guidelines.md`
- Modify: `DURUM.md`

**Interfaces:**
- Consumes: çalışan uygulama (`sofra` veritabanı, port 8091).

- [ ] **Step 1: Uygulamayı geliştirme veritabanıyla başlat**

Run (arka planda): `SOFRA_PORT=8091 mvn -B -ntp spring-boot:run` (Git Bash, `run_in_background`)
Expected: günlükte `Started SofraApplication` ve `Successfully applied 2 migrations`. Kontrol: `curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1:8091/` → `200`.

- [ ] **Step 2: Ekran kanıtı al** (`playwright-cli`)

```bash
export PATH=$PATH:/c/Users/samet/AppData/Roaming/npm; export CLAUDE_JOB_DIR='C:\Users\samet\.claude\jobs\sofra'
K=docs/kanit/dilim-2026-10-15; mkdir -p $K
P=http://127.0.0.1:8091
playwright-cli open about:blank --browser=msedge
playwright-cli resize 390 844
playwright-cli goto $P/;                              playwright-cli screenshot --filename=$K/telefon-kesfet.png
playwright-cli goto $P/tarif/etli-kuru-fasulye;       playwright-cli screenshot --filename=$K/telefon-tarif.png --full-page
# sepete ekle: formu gönder
playwright-cli eval "() => document.querySelector('form.cta-bar button').click()"
playwright-cli screenshot --filename=$K/telefon-sepet.png --full-page
playwright-cli resize 1280 800
playwright-cli goto $P/;                              playwright-cli screenshot --filename=$K/laptop-kesfet.png --full-page
playwright-cli goto $P/sepet;                         playwright-cli screenshot --filename=$K/laptop-sepet.png
# koyu tema
playwright-cli eval "() => { document.documentElement.dataset.theme = 'dark'; }"
playwright-cli screenshot --filename=$K/laptop-sepet-koyu.png
# taşma ölçümü 390 px
playwright-cli resize 390 844; playwright-cli goto $P/tarif/etli-kuru-fasulye
playwright-cli eval "() => ({ scrollWidth: document.documentElement.scrollWidth, innerWidth: window.innerWidth })"
playwright-cli kill-all
```
Expected: 6 PNG dosyası; taşma ölçümünde `scrollWidth <= innerWidth` (yatay kaydırma yok). Ekran görüntülerini aç ve gör: Türkçe harfler doğru, `₺` görünüyor, fotoğraf kırpılmamış, sepette "Migros" ve "677,75 ₺".

- [ ] **Step 3: `web-design-guidelines` taraması**

`web-design-guidelines` becerisini çağır; `src/main/resources/templates/*.html` ve `static/css/sofra.css` için bulguları `docs/kanit/dilim-2026-10-15/web-design-guidelines.md` dosyasına yaz. Düzeltilecek bulguları düzelt, testleri yeniden çalıştır (`mvn -B -ntp test`). Beceri çalışmadıysa bunu dosyaya açıkça yaz; "kullandım" deme.

- [ ] **Step 4: Uygulamayı durdur**

Run (PowerShell): `Get-CimInstance Win32_Process -Filter "Name='java.exe'" | Where-Object { $_.CommandLine -like '*SofraApplication*' -or $_.CommandLine -like '*sofra*spring-boot*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }`
Expected: `curl http://127.0.0.1:8091/` bağlanamaz.

- [ ] **Step 5: `README.md` yaz**

```markdown
# Sofra

Türkçe tarif → market uygulaması (3 in 1: Nesne Tabanlı Programlama, Veri Tabanları, Programlamada Yeni Eğilimler).
Fiyatlar marketfiyati.org.tr verisinden (tarihli anlık görüntü). Tarifler kaynak linkli. Ödeme sahte.

## Çalıştır
1. MySQL (ilk kez): `powershell -File scripts\mysql-kur.ps1`. Sonraki sefer: `scripts\mysql-baslat.ps1`.
2. `mvn -B -ntp spring-boot:run` (port 8090; `SOFRA_PORT` ile değişir).
3. Test: `mvn -B -ntp test` (yalnız `sofra_test` veritabanına gider).

## Belgeler
- Tasarım: `docs/superpowers/specs/2026-10-15-sofra-design.md`
- Plan: `docs/superpowers/plans/`
- Kanıt: `docs/kanit/`
- Ertelenenler: `docs/SONRA.md`
```

- [ ] **Step 6: `docs/SONRA.md` yaz**

```markdown
# Sonra (Plan 2 ve ötesi)

## Plan 2 (bitti listesinin kalanı)
- Giriş ve kayıt (BCrypt).
- Sahte ödeme ekranı, "Demo: ödeme alınmaz" notu, sipariş kaydı (tablolar `cart`, `orders`, `order_item`; view `v_recipe_cost`; saklı yordam `sp_recipe_cost`; tetikleyici).
- Kalan 14 tarif (her biri kaynaklı, fotoğraflı, elle eşleştirmeli) ve tam fiyat anlık görüntüsü (`tools/harvest_prices.py`).
- "Fiyatları güncelle" düğmesi (`LivePriceSource`, sonucu görünür).
- Pişirme modu, çevrimdışı alışveriş listesi, yüksek kontrast ve büyük yazı modu, ses ve titreşim.
- Pazarlama planı (1 sayfa), üç ders sunum klasörleri.

## Bilinen sınırlar
- Tek markette tüm malzemenin bulunması garanti değil; şimdilik yalnız Migros etli kuru fasulyenin 5 malzemesini karşılıyor. Eşleştirmeyi genişlet (anahtar kelime ve paket aralığı).
- Lira işareti (₺) Geist'te yok; sistem yazı tipinden gelir.
- Wikimedia fotoğrafları çoğunlukla amatör çekim; her tarif için en iyisi seçilecek ya da Samet çekecek.

## Fikirler
- "Evde var" kutusu, kart üstünde fiyat, sipariş geçmişi, market seçici, favoriler, yorumlar, filtreler, sesle komut.
```

- [ ] **Step 7: `DURUM.md` güncelle**

```
son_güncelleme: 2026-10-15
nerede_kaldık: Plan 1 bitti: Maven iskeleti, MySQL 3407, şema, OOP çekirdeği, gerçek Migros snapshot'ı, Keşfet/Tarif/Sepet sayfaları, 37 test, ekran kanıtı `docs/kanit/dilim-2026-10-15/`.
sıradaki_adım: Samet dilimi görür ve onaylar; sonra Plan 2 yazılır (giriş, ödeme, kalan tarifler).
blokaj: yok
kararlar: [[beyin/Kararlar/Kararlar]] › `## tarif-market`
```

- [ ] **Step 8: Nihai doğrulama**

Run: `mvn -B -ntp test`
Expected: 37 test geçer. Ekran görüntülerini Samet'e göster (`SendUserFile`).

---

## Öz değerlendirme (plan yazarı)

**Spec kapsamı:** Bölüm 4 (palet, tipografi, şekil, simge, CSP, yasaklar) Görev 8-9; bölüm 5 ekran 2-4 Görev 8; bölüm 7 veri/tablolar Görev 2, 6, 7; bölüm 8 mimari Görev 2-7; bölüm 9 test ve kanıt Görev 8-9. Plan 2'ye bırakılanlar "Kapsam" ve `SONRA.md` içinde adlandırıldı. Boşluk yok.

**Yer tutucu taraması:** "TBD", "uygun şekilde" gibi ifade yok; her kod adımında kod var. Üretilen dosya (V2) üreteç betiği ve doğrulama sayılarıyla tanımlı.

**Tür tutarlılığı:** `Money.ofKurus/ofLira/plus/times/format`, `Offer(ingredientId, product, chain, price, priceTime)`, `PricingResult.Priced/NoCompleteChain/NothingToBuy`, `PricedLine.packText()`, `CartLines.merge`, `CartSession.add/slugs`, `RecipeRepository.findAll/findBySlug` görevler boyunca aynı adlarla kullanıldı.

**Bilinen risk:** Gerçek fiyat testi (`67775`) snapshot dosyasına bağlı; dosya değişirse test ve sayfa testi birlikte güncellenir. Strateji testleri bu riskten bağımsızdır (sahte kaynak).
