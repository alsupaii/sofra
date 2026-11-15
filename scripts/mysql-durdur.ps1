$bin = 'C:\Program Files\MySQL\MySQL Server 8.0\bin'
& "$bin\mysqladmin.exe" --no-defaults -h 127.0.0.1 -P 3407 -u root shutdown
Write-Output 'Sofra MySQL durduruldu.'
