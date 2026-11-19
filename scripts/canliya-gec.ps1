# Sofra canliya gecis. Tek betik, tek izin.
#   1) Sofra MySQL'i (3407) acik degilse acar.
#   2) sofra veritabaninin soguk yedegini alir (~/.sofra/yedek).
#   3) Calisan eski Sofra'yi durdurur, yeni jar'i ~/.sofra/app altina kopyalar ve baslatir (port 8090).
#   4) /health cevap verene kadar bekler.
#   5) Yalniz -Tunel verilirse: Sofra tuneli (cloudflared, izleme portu 20242) kapaliysa acar. Bekci'nin tuneline (20241) dokunmaz.
#   6) Yalniz -Tunel verilirse: tunel adresini yazar ve ~/.sofra/adres.txt dosyasina kaydeder.
# Varsayilan: tunel ACILMAZ, Sofra yalniz bu bilgisayarda calisir (Samet 19.11: internete acma yok).
param([switch]$Tunel)
$ErrorActionPreference = 'Stop'
$root = Join-Path $HOME '.sofra'
$proje = Split-Path $PSScriptRoot -Parent
# Surum numarasi degisir (0.1.0 -> 0.2.0); adi sabit yazma. .original dosyasi Spring'in ham jar'idir, alinmaz.
$jar = Get-ChildItem (Join-Path $proje 'target') -Filter 'sofra-*.jar' -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
if (-not $jar) { $jar = Join-Path $proje 'target\sofra-*.jar' }
$java = 'C:\Program Files\Eclipse Adoptium\jdk-21.0.11.10-hotspot\bin\java.exe'
$mysqlBin = 'C:\Program Files\MySQL\MySQL Server 8.0\bin'
$port = 8090
if (-not (Test-Path $jar)) { throw "Jar yok: $jar. Once: mvn -B -ntp package" }

# 1) MySQL
& (Join-Path $PSScriptRoot 'mysql-baslat.ps1')

# 2) Yedek
$yedek = Join-Path $root 'yedek'
New-Item -ItemType Directory -Force -Path $yedek | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$dump = Join-Path $yedek "sofra-$stamp.sql"
$p = Start-Process -FilePath "$mysqlBin\mysqldump.exe" -ArgumentList @('--no-defaults', '-h', '127.0.0.1', '-P', '3407', '-u', 'sofra', '-psofra-dev', '--single-transaction', '--no-tablespaces', 'sofra') -RedirectStandardOutput $dump -RedirectStandardError (Join-Path $yedek 'son-yedek-hata.log') -Wait -PassThru -WindowStyle Hidden
if ($p.ExitCode -ne 0 -or (Get-Item $dump).Length -eq 0) { throw "Yedek alinamadi (cikis kodu $($p.ExitCode)). Gecis durduruldu. Gunluk: $yedek\son-yedek-hata.log" }
Write-Output "Yedek: $dump"

# 3) Eski sureci durdur, yeni jar'i baslat. Eski jar sofra.jar.prev olarak saklanir.
Get-CimInstance Win32_Process -Filter "Name='java.exe'" | Where-Object { $_.CommandLine -like '*\.sofra\app\sofra.jar*' } | ForEach-Object {
  Write-Output "Eski Sofra durduruluyor (pid $($_.ProcessId))"
  Stop-Process -Id $_.ProcessId -Force
}
Start-Sleep -Seconds 2
if (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue) {
  throw "Port $port hala dolu (baska bir Sofra ya da program). Gecis durduruldu; once o sureci kapat."
}
$app = Join-Path $root 'app'
New-Item -ItemType Directory -Force -Path $app | Out-Null
$current = Join-Path $app 'sofra.jar'
$prev = Join-Path $app 'sofra.jar.prev'
if (Test-Path $current) { Copy-Item $current $prev -Force }
Copy-Item $jar $current -Force

function Start-Sofra {
  $env:SOFRA_PORT = "$port"
  return Start-Process -FilePath $java -ArgumentList @('-jar', $current) -WorkingDirectory $app -WindowStyle Hidden -RedirectStandardOutput (Join-Path $app 'app.log') -RedirectStandardError (Join-Path $app 'app-hata.log') -PassThru
}
function Wait-Health($proc) {
  for ($i = 0; $i -lt 60; $i++) {
    Start-Sleep -Seconds 2
    if ($proc.HasExited) { return $null }
    try {
      $h = Invoke-RestMethod -Uri "http://127.0.0.1:$port/health" -TimeoutSec 3
      $owner = (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1).OwningProcess
      if ($h.status -eq 'UP' -and $owner -eq $proc.Id) { return $h }
    } catch { }
  }
  return $null
}

# 4) Saglik: yeni surum acilmazsa eski jar geri konur
$proc = Start-Sofra
$h = Wait-Health $proc
if (-not $h) {
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
  if (Test-Path $prev) {
    Copy-Item $prev $current -Force
    $proc = Start-Sofra
    $h = Wait-Health $proc
    throw "Yeni surum acilmadi; eski surum geri yuklendi (calisiyor: $([bool]$h)). Gunluk: $app\app.log"
  }
  throw "Sofra 120 saniyede acilmadi. Gunluk: $app\app.log"
}
Write-Output "Sofra calisiyor: tarif $($h.recipes), fiyat $($h.prices), fiyat tarihi $($h.priceDate), surum $($h.version)"
if (-not $Tunel) { Write-Output "Tunel acilmadi (yalniz yerel): http://127.0.0.1:$port"; return }

# 5) Tunel
$url = $null
try { $t = (Invoke-RestMethod -Uri 'http://127.0.0.1:20242/quicktunnel' -TimeoutSec 3).hostname; if ($t) { $url = "https://$t" } } catch { }
if (-not $url) {
  $cf = Join-Path $env:LOCALAPPDATA 'Bekci\cloudflared.exe'
  if (-not (Test-Path $cf)) { throw "cloudflared bulunamadi: $cf" }
  $cfLog = Join-Path $root 'tunel.log'
  if (Test-Path $cfLog) { Remove-Item $cfLog -Force }
  Start-Process -FilePath $cf -ArgumentList @('tunnel', '--no-autoupdate', '--metrics', '127.0.0.1:20242', '--url', "http://127.0.0.1:$port") -WindowStyle Hidden -RedirectStandardError $cfLog | Out-Null
  for ($i = 0; $i -lt 30 -and -not $url; $i++) {
    Start-Sleep -Seconds 2
    $m = Select-String -Path $cfLog -Pattern 'https://[a-z0-9-]+\.trycloudflare\.com' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($m) { $url = $m.Matches[0].Value }
  }
}
if (-not $url) { throw 'Tunel adresi okunamadi. Gunluk: ~/.sofra/tunel.log' }

# 6) Adres
Set-Content -Path (Join-Path $root 'adres.txt') -Value $url -Encoding ascii
$durum = 'bekleniyor'
for ($i = 0; $i -lt 10; $i++) {
  try { $durum = (Invoke-WebRequest -Uri "$url/health" -UseBasicParsing -TimeoutSec 15).StatusCode; break } catch { $durum = $_.Exception.Message; Start-Sleep -Seconds 3 }
}
Write-Output "Tunel /health: $durum"
Write-Output "CANLI ADRES: $url"
