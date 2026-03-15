import 'package:flutter/material.dart';

/// Тема и цвета приложения
class AppTheme {
  AppTheme._();

  // ── Основные цвета ──────────────────────────────────────────────────────────
  static const Color primaryBlue   = Color(0xFF4A90D9);
  static const Color primaryPurple = Color(0xFF7C4DFF);

  // ── Фоны тёмной темы ────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0D0D1A);
  static const Color darkSurface    = Color(0xFF1A1A2E);
  static const Color darkCard       = Color(0xFF16213E);

  // ── Цвета статуса подключения ────────────────────────────────────────────────
  static const Color statusConnected    = Color(0xFF00E676); // зелёный
  static const Color statusConnecting   = Color(0xFFFFD600); // жёлтый
  static const Color statusDisconnected = Color(0xFFFF1744); // красный

  // ── Градиент кнопки / логотипа ───────────────────────────────────────────────
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [Color(0xFF4A90D9), Color(0xFF7C4DFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Тёмная тема (по умолчанию) ───────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: primaryPurple,
        secondary: primaryBlue,
        surface: darkSurface,
      ),
      scaffoldBackgroundColor: darkBackground,
      cardColor: darkCard,
      // Стиль диалогов
      dialogTheme: const DialogThemeData(
        backgroundColor: darkCard,
      ),
      // Стиль SnackBar
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    );
  }

  // ── Светлая тема ─────────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: primaryPurple,
        secondary: primaryBlue,
      ),
    );
  }
}
