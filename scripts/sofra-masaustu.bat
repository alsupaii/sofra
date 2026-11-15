@echo off
rem Sofra masaustu penceresi (Java Swing). Web sitesiyle ayni Java siniflari, ayni veritabani (salt okunur).
rem Jar'in kopyasi %USERPROFILE%\.sofra\panel altindan calisir; derleme target'taki jar'i degistirebilir.
cd /d "%~dp0.."
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\mysql-baslat.ps1 >nul
for /f "delims=" %%j in ('dir /b /o-d target\sofra-*.jar') do (set JAR=target\%%j& goto :bulundu)
echo Sofra jar'i yok. Once: mvn -B -ntp package
pause
exit /b 1
:bulundu
if not exist "%USERPROFILE%\.sofra\panel" mkdir "%USERPROFILE%\.sofra\panel"
copy /y "%JAR%" "%USERPROFILE%\.sofra\panel\sofra-masaustu.jar" >nul 2>&1
start "" "C:\Program Files\Eclipse Adoptium\jdk-21.0.11.10-hotspot\bin\javaw.exe" -Dloader.main=com.sofra.masaustu.SofraMasaustu -cp "%USERPROFILE%\.sofra\panel\sofra-masaustu.jar" org.springframework.boot.loader.launch.PropertiesLauncher
