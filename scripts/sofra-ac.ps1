# Sofra'yi bu bilgisayarda uygulama olarak acar. Internete acilmaz (yalniz 127.0.0.1).
#   1) Sofra MySQL'i (3407) acik degilse acar.
#   2) Sofra calismiyorsa en yeni jar'i ~/.sofra/app altina kopyalar ve baslatir (port 8090).
#   3) /health cevap verince Edge'i uygulama penceresi olarak acar (adres cubugu yok).
#      /ac adresi: giris yoksa tanitim, giris varsa Kesfet.
# Kullanim: masaustundeki "Sofra" kisayolu. Pencere acmadan denemek icin: -PencereYok
param([switch]$PencereYok)
$ErrorActionPreference = 'Stop'
$root = Join-Path $HOME '.sofra'
$proje = Split-Path $PSScriptRoot -Parent
# target altindaki en yeni Sofra jar'i (surum numarasi degisince betik bozulmasin)
$jar = Get-ChildItem (Join-Path $proje 'target') -Filter 'sofra-*.jar' -ErrorAction SilentlyContinue |
  Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
if (-not $jar) { $jar = Join-Path $proje 'target\yok.jar' }
$java = 'C:\Program Files\Eclipse Adoptium\jdk-21.0.11.10-hotspot\bin\java.exe'
$port = 8090
$adres = "http://127.0.0.1:$port/ac"

& (Join-Path $PSScriptRoot 'mysql-baslat.ps1') | Out-Null

function Test-Sofra {
  try { return (Invoke-RestMethod -Uri "http://127.0.0.1:$port/health" -TimeoutSec 3).status -eq 'UP' } catch { return $false }
}

if (-not (Test-Sofra)) {
  if (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue) {
    throw "Port $port baska bir program tarafindan kullaniliyor."
  }
  $app = Join-Path $root 'app'
  New-Item -ItemType Directory -Force -Path $app | Out-Null
  $current = Join-Path $app 'sofra.jar'
  if ((Test-Path $jar) -and (-not (Test-Path $current) -or (Get-Item $jar).LastWriteTime -gt (Get-Item $current).LastWriteTime)) {
    Copy-Item $jar $current -Force
  }
  if (-not (Test-Path $current)) { throw "Sofra jar'i yok. Once: mvn -B -ntp package" }
  $env:SOFRA_PORT = "$port"
  $proc = Start-Process -FilePath $java -ArgumentList @('-jar', $current) -WorkingDirectory $app -WindowStyle Hidden -RedirectStandardOutput (Join-Path $app 'app.log') -RedirectStandardError (Join-Path $app 'app-hata.log') -PassThru
  $ok = $false
  for ($i = 0; $i -lt 60 -and -not $ok; $i++) {
    Start-Sleep -Seconds 2
    if ($proc.HasExited) { throw "Sofra kapandi. Gunluk: $app\app.log" }
    $ok = Test-Sofra
  }
  if (-not $ok) { throw "Sofra 120 saniyede acilmadi. Gunluk: $app\app.log" }
}

if ($PencereYok) {
  Write-Output "Sofra hazir: $adres"
  exit 0
}
$edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($edge) {
  Start-Process -FilePath $edge -ArgumentList @("--app=$adres", '--window-size=1100,820')
} else {
  Start-Process $adres
}
