@echo off
set FLUTTER=C:\Users\Asus\Desktop\flutter\bin\flutter.bat

echo === VLESS VPN - Сборка Windows EXE ===
echo.

cd /d "%~dp0"

echo [1/4] Проверка Flutter...
"%FLUTTER%" --version
if errorlevel 1 (
    echo ОШИБКА: Flutter не найден по пути C:\Users\Asus\Desktop\flutter
    pause
    exit /b 1
)

echo.
echo [2/4] Включение Windows desktop...
"%FLUTTER%" config --enable-windows-desktop

echo.
echo [3/4] Установка зависимостей...
"%FLUTTER%" pub get

echo.
echo [4/4] Сборка EXE...
"%FLUTTER%" build windows --release
if errorlevel 1 (
    echo ОШИБКА: Сборка не удалась.
    echo Убедитесь, что установлен Visual Studio 2022 с компонентом:
    echo   "Desktop development with C++"
    pause
    exit /b 1
)

echo.
echo === EXE собран! ===
echo Файл: build\windows\x64\runner\Release\vless_vpn.exe
echo.
echo ВАЖНО: Скачайте xray.exe → https://github.com/XTLS/Xray-core/releases
echo и положите рядом с vless_vpn.exe
echo.
explorer build\windows\x64\runner\Release\
pause
