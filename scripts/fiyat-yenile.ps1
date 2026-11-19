# Sofra fiyat yenileme. Surum cikarmadan, yalniz veritabanina bugunku fiyati yazar.
#   1) Sofra MySQL'i (3407) acik degilse acar.
#   2) Veritabaninin yedegini alir (~/.sofra/yedek).
#   3) Eslenmis urunlerin listesini veritabanindan okur.
#   4) tools/refresh_prices.py --canli ile bugunku fiyati ceker (saniyede 1 istek, ~5 dakika).
#      Urunlerin %60'indan azi bulunursa durur; hicbir sey yazilmaz.
#   5) Uretilen SQL'i tek islemde uygular: yeni fiyat eklenir, bugun satilmayan cift silinir.
# Uygulamayi durdurmaz; sayfa yenilenince yeni fiyat gorunur.
# Prova: -Veritabani sofra_test (testlerin veritabani; testler bir sonraki kosuda onu bastan kurar).
param([ValidateSet('sofra', 'sofra_test')][string]$Veritabani = 'sofra')
$ErrorActionPreference = 'Stop'
$root = Join-Path $HOME '.sofra'
$proje = Split-Path $PSScriptRoot -Parent
$mysqlBin = 'C:\Program Files\MySQL\MySQL Server 8.0\bin'
$baglanti = @('--no-defaults', '--default-character-set=utf8mb4', '-h', '127.0.0.1', '-P', '3407', '-u', 'sofra', '-psofra-dev')
$is = Join-Path $root 'fiyat'
New-Item -ItemType Directory -Force -Path $is | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'

function Invoke-Mysql([string[]]$ekArg, [string]$girdi, [string]$cikti) {
  $hata = Join-Path $is 'mysql-hata.log'
  $a = @{ FilePath = "$mysqlBin\mysql.exe"; ArgumentList = ($baglanti + $ekArg + @($Veritabani)); Wait = $true; PassThru = $true
          WindowStyle = 'Hidden'; RedirectStandardError = $hata; RedirectStandardOutput = $cikti }
  if ($girdi) { $a.RedirectStandardInput = $girdi }
  $p = Start-Process @a
  if ($p.ExitCode -ne 0) { throw "mysql hata verdi (cikis $($p.ExitCode)): $(Get-Content $hata -Raw)" }
}

# 1) MySQL
& (Join-Path $PSScriptRoot 'mysql-baslat.ps1')

# 2) Yedek
$yedek = Join-Path $root 'yedek'
New-Item -ItemType Directory -Force -Path $yedek | Out-Null
$dump = Join-Path $yedek "$Veritabani-fiyat-$stamp.sql"
$p = Start-Process -FilePath "$mysqlBin\mysqldump.exe" -ArgumentList ($baglanti + @('--single-transaction', '--no-tablespaces', $Veritabani)) -RedirectStandardOutput $dump -RedirectStandardError (Join-Path $yedek 'son-yedek-hata.log') -Wait -PassThru -WindowStyle Hidden
if ($p.ExitCode -ne 0 -or (Get-Item $dump).Length -eq 0) { throw "Yedek alinamadi (cikis $($p.ExitCode)). Hicbir sey degismedi." }
Write-Output "Yedek: $dump"

# 3) Urun listesi (yalniz bir malzemeye bagli urunler)
$tsv = Join-Path $is "urunler-$stamp.tsv"
$sorgu = Join-Path $is 'urun-sorgu.sql'
Set-Content -Path $sorgu -Encoding ascii -Value 'SELECT DISTINCT p.external_id, p.title FROM product p JOIN ingredient_product ip ON ip.product_id = p.id ORDER BY p.external_id;'
Invoke-Mysql @('-N', '-B') $sorgu $tsv
$sayim = (Get-Content $tsv -Encoding utf8 | Where-Object { $_ }).Count
Write-Output "Urun: $sayim"
$once = Join-Path $is 'once.txt'
$say = Join-Path $is 'say.sql'
Set-Content -Path $say -Encoding ascii -Value 'SELECT COUNT(*), DATE_FORMAT(MAX(index_time), ''%d.%m.%Y'') FROM price_snapshot;'
Invoke-Mysql @('-N', '-B') $say $once
Write-Output "Once: fiyat satiri ve en yeni tarih: $((Get-Content $once) -join ' ')"

# 4) Fiyatlari cek
$json = Join-Path $is "fiyat-$stamp.json"
$sql = Join-Path $is "fiyat-$stamp.sql"
$env:PYTHONIOENCODING = 'utf-8'
$env:PYTHONDONTWRITEBYTECODE = '1'
& python (Join-Path $proje 'tools\refresh_prices.py') --canli $tsv $json $sql | Select-Object -Last 1
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $sql)) { throw "Fiyat cekilemedi; veritabani degismedi. Ayrinti yukarida." }

# 5) Uygula (tek islem)
Invoke-Mysql @() $sql (Join-Path $is 'uygula.log')
$sonra = Join-Path $is 'sonra.txt'
Invoke-Mysql @('-N', '-B') $say $sonra
Write-Output "Sonra: fiyat satiri ve en yeni tarih: $((Get-Content $sonra) -join ' ')"
Write-Output "Fiyat verisi: $json"
