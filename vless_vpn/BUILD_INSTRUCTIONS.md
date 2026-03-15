# Инструкции по сборке VLESS VPN

## Требования

- Flutter SDK 3.16+ (https://docs.flutter.dev/get-started/install)
- Android SDK (для APK): API 21+, Build Tools 34
- Windows SDK + Visual Studio 2022 с компонентом "Desktop development with C++" (для EXE)

---

## Первый запуск

После установки Flutter выполните в папке проекта:

```bash
cd vless_vpn
flutter pub get
```

---

## Сборка APK (Android)

```bash
# Debug APK (для тестирования)
flutter build apk --debug

# Release APK (для установки)
flutter build apk --release

# APK будет в: build/app/outputs/flutter-apk/app-release.apk
```

### Разрешить установку из неизвестных источников на телефоне:
Настройки → Безопасность → Установка из неизвестных источников → Включить

---

## Сборка EXE (Windows)

```bash
flutter config --enable-windows-desktop
flutter build windows --release

# EXE будет в: build/windows/x64/runner/Release/vless_vpn.exe
```

> **Важно для Windows:** `flutter_v2ray` на Windows требует наличия
> исполняемого файла `xray.exe` в одной папке с `vless_vpn.exe`.
> Скачайте Xray-core с https://github.com/XTLS/Xray-core/releases
> и поместите `xray.exe` рядом с EXE-файлом приложения.

---

## Настройка Telegram-поддержки

Откройте файл `lib/providers/settings_provider.dart` и замените:

```dart
static const String telegramSupportUrl = 'https://t.me/your_support_bot';
```

на ссылку вашего бота.

---

## Подписание APK для публикации в Play Store

1. Создайте keystore:
```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

2. Создайте файл `android/key.properties`:
```
storePassword=<пароль>
keyPassword=<пароль>
keyAlias=upload
storeFile=<путь до upload-keystore.jks>
```

3. Обновите `android/app/build.gradle` для чтения `key.properties`.

---

## Структура проекта

```
vless_vpn/
├── lib/
│   ├── main.dart                  ← Точка входа
│   ├── app.dart                   ← Корневой виджет + тема
│   ├── theme/
│   │   └── app_theme.dart         ← Цвета и темы
│   ├── models/
│   │   └── vless_config.dart      ← Модель конфигурации
│   ├── utils/
│   │   └── vless_parser.dart      ← Парсер vless:// ссылок
│   ├── services/
│   │   └── vpn_service.dart       ← Обёртка flutter_v2ray
│   ├── providers/
│   │   ├── vpn_provider.dart      ← Состояние VPN
│   │   └── settings_provider.dart ← Настройки
│   ├── widgets/
│   │   ├── connect_button.dart    ← Анимированная кнопка
│   │   ├── speed_indicator.dart   ← Скорость трафика
│   │   └── status_chip.dart       ← Статус подключения
│   └── screens/
│       ├── home_screen.dart       ← Главный экран
│       ├── key_input_screen.dart  ← Ввод VLESS ключа
│       └── settings_screen.dart   ← Настройки
├── android/
│   └── app/
│       ├── build.gradle           ← minSdk=21 (требует flutter_v2ray)
│       └── src/main/
│           ├── AndroidManifest.xml
│           └── kotlin/.../MainActivity.kt
├── pubspec.yaml
└── test/
    └── widget_test.dart
```
