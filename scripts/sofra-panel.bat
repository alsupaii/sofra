@echo off
rem Sofra Yonetim Paneli: telefon sunucusunu (veritabani, site, internet yayini) bu bilgisayardan yonetir.
rem Jar'in kopyasi %USERPROFILE%\.sofra\panel altindan calisir; boylece derleme (mvn package) target'taki jar'i degistirebilir.
cd /d "%~dp0.."
for /f "delims=" %%j in ('dir /b /o-d target\sofra-*.jar') do (set JAR=target\%%j& goto :bulundu)
echo Sofra jar'i yok. Once: mvn -B -ntp package
pause
exit /b 1
:bulundu
if not exist "%USERPROFILE%\.sofra\panel" mkdir "%USERPROFILE%\.sofra\panel"
copy /y "%JAR%" "%USERPROFILE%\.sofra\panel\sofra-panel.jar" >nul 2>&1
start "" "C:\Program Files\Eclipse Adoptium\jdk-21.0.11.10-hotspot\bin\javaw.exe" -Dloader.main=com.sofra.panel.SofraPanel -cp "%USERPROFILE%\.sofra\panel\sofra-panel.jar" org.springframework.boot.loader.launch.PropertiesLauncher
