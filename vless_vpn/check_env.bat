@echo off
set FLUTTER=C:\Users\Asus\Desktop\flutter\bin\flutter.bat

echo === Проверка окружения для сборки VLESS VPN ===
echo.

echo [Flutter]
"%FLUTTER%" --version 2>nul
if errorlevel 1 (
    echo   ОШИБКА: Flutter не найден по пути C:\Users\Asus\Desktop\flutter
) else (
    echo   OK
)

echo.
echo [Flutter doctor]
"%FLUTTER%" doctor

echo.
pause
