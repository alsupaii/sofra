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
