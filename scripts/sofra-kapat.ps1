# Sofra uygulamasini ve Sofra MySQL'ini kapatir. Bekci'ye dokunmaz.
Get-CimInstance Win32_Process -Filter "Name='java.exe'" | Where-Object { $_.CommandLine -like '*\.sofra\app\sofra.jar*' } | ForEach-Object {
  Stop-Process -Id $_.ProcessId -Force
  Write-Output "Sofra kapatildi (pid $($_.ProcessId))."
}
& (Join-Path $PSScriptRoot 'mysql-durdur.ps1')
