import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Провайдер настроек приложения.
/// Хранит параметры пользователя в SharedPreferences.
class SettingsProvider extends ChangeNotifier {
  // ── Состояние ────────────────────────────────────────────────────────────────

  bool _isDarkTheme  = true;
  bool _autoConnect  = false;

  static const String _appVersion = '1.0.0';

  // ── URL внешней поддержки (замените на ваш Telegram бот) ────────────────────
  static const String telegramSupportUrl = 'https://t.me/your_support_bot';

  // ── Геттеры ──────────────────────────────────────────────────────────────────

  bool   get isDarkTheme => _isDarkTheme;
  bool   get autoConnect => _autoConnect;
  String get appVersion  => _appVersion;

  // ── Инициализация ─────────────────────────────────────────────────────────────

  /// Загружает настройки из SharedPreferences. Вызывать перед runApp.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkTheme = prefs.getBool('dark_theme')   ?? true;
    _autoConnect = prefs.getBool('auto_connect') ?? false;
    notifyListeners();
  }

  // ── Мутации ──────────────────────────────────────────────────────────────────

  /// Переключить тему светлая/тёмная.
  Future<void> toggleTheme() async {
    _isDarkTheme = !_isDarkTheme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_theme', _isDarkTheme);
    notifyListeners();
  }

  /// Переключить автоподключение при запуске.
  Future<void> toggleAutoConnect() async {
    _autoConnect = !_autoConnect;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_connect', _autoConnect);
    notifyListeners();
  }
}
