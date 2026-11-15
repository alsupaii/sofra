$ErrorActionPreference = 'Stop'
$bin = 'C:\Program Files\MySQL\MySQL Server 8.0\bin'
$data = Join-Path $HOME '.sofra\mysql-data'
$log = Join-Path $HOME '.sofra\mysqld.log'
if (Get-NetTCPConnection -LocalPort 3407 -State Listen -ErrorAction SilentlyContinue) {
  Write-Output 'Sofra MySQL zaten calisiyor (3407).'
  exit 0
}
Start-Process -FilePath "$bin\mysqld.exe" -ArgumentList @('--no-defaults', "--datadir=$data", '--port=3407', '--bind-address=127.0.0.1', '--mysqlx=OFF', '--log-bin-trust-function-creators=1', '--console') -WindowStyle Hidden -RedirectStandardError $log
for ($i = 0; $i -lt 40; $i++) {
  Start-Sleep -Milliseconds 500
  if (Get-NetTCPConnection -LocalPort 3407 -State Listen -ErrorAction SilentlyContinue) {
    Write-Output 'Sofra MySQL hazir (3407).'
    exit 0
  }
}
throw "MySQL 20 saniyede acilmadi. Gunluk: $log"
