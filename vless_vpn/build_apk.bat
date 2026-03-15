@echo off
set FLUTTER=C:\Users\Asus\Desktop\flutter\bin\flutter.bat

echo === VLESS VPN - Сборка APK ===
echo.

cd /d "%~dp0"

echo [1/3] Проверка Flutter...
"%FLUTTER%" --version
if errorlevel 1 (
    echo ОШИБКА: Flutter не найден по пути C:\Users\Asus\Desktop\flutter
    pause
    exit /b 1
)

echo.
echo [2/3] Установка зависимостей...
"%FLUTTER%" pub get
if errorlevel 1 (
    echo ОШИБКА: pub get завершился с ошибкой
    pause
    exit /b 1
)

echo.
echo [3/3] Сборка Release APK...
"%FLUTTER%" build apk --release
if errorlevel 1 (
    echo ОШИБКА: Сборка не удалась. Смотрите лог выше.
    pause
    exit /b 1
)

echo.
echo === APK собран успешно! ===
echo Файл: build\app\outputs\flutter-apk\app-release.apk
echo.
explorer build\app\outputs\flutter-apk\
pause
