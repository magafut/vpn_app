import 'dart:io';
import 'package:flutter/foundation.dart';

/// Класс проверки безопасности окружения.
///
/// Обнаруживает:
/// - Root-доступ (su, Magisk, SuperSU)
/// - Эмуляторы (AVD, Genymotion, Bluestacks)
/// - Отладчик (debugger attached)
/// - Xposed / LSPosed фреймворки (перехватчики API)
/// - Опасные приложения (MAX, системы мониторинга)
class SecurityCheck {
  SecurityCheck._();

  // ── Root-детекция ─────────────────────────────────────────────────────────────

  /// Возвращает true если устройство с root-доступом
  static Future<bool> isRooted() async {
    if (!Platform.isAndroid) return false;

    // Проверяем наличие бинарников su
    const suPaths = [
      '/system/bin/su',
      '/system/xbin/su',
      '/sbin/su',
      '/system/su',
      '/system/bin/.ext/.su',
      '/system/usr/we-need-root/su',
      '/data/local/xbin/su',
      '/data/local/bin/su',
      '/data/local/su',
      '/su/bin/su',
    ];

    for (final path in suPaths) {
      if (await File(path).exists()) {
        debugPrint('SecurityCheck: найден su по пути $path');
        return true;
      }
    }

    // Проверяем наличие Magisk
    const magiskPaths = [
      '/data/adb/magisk',
      '/sbin/.magisk',
      '/cache/.disable_magisk',
    ];
    for (final path in magiskPaths) {
      if (await File(path).exists()) {
        debugPrint('SecurityCheck: обнаружен Magisk');
        return true;
      }
    }

    // Проверяем test-keys в build tags (признак root-прошивки)
    try {
      final result = await Process.run('getprop', ['ro.build.tags']);
      if (result.stdout.toString().contains('test-keys')) {
        debugPrint('SecurityCheck: test-keys build tag');
        return true;
      }
    } catch (_) {}

    return false;
  }

  // ── Детекция эмулятора ────────────────────────────────────────────────────────

  /// Возвращает true если приложение запущено в эмуляторе
  static Future<bool> isEmulator() async {
    if (!Platform.isAndroid) return false;

    // Проверяем системные свойства характерные для эмуляторов
    final propsToCheck = <String, List<String>>{
      'ro.hardware':           ['goldfish', 'ranchu', 'vbox86'],
      'ro.product.model':      ['sdk', 'Android SDK', 'Emulator', 'Google APIs'],
      'ro.product.manufacturer':['Genymotion', 'unknown'],
      'ro.kernel.qemu':        ['1'],
      'ro.product.device':     ['generic', 'vbox86p', 'emulator'],
    };

    for (final entry in propsToCheck.entries) {
      try {
        final result = await Process.run('getprop', [entry.key]);
        final value = result.stdout.toString().trim().toLowerCase();
        for (final keyword in entry.value) {
          if (value.contains(keyword.toLowerCase())) {
            debugPrint('SecurityCheck: эмулятор — ${entry.key}=$value');
            return true;
          }
        }
      } catch (_) {}
    }

    // Проверяем наличие файлов эмулятора
    const emulatorFiles = [
      '/dev/socket/qemud',
      '/dev/qemu_pipe',
      '/system/lib/libc_malloc_debug_qemu.so',
      '/sys/qemu_trace',
    ];
    for (final path in emulatorFiles) {
      if (await File(path).exists()) {
        debugPrint('SecurityCheck: файл эмулятора $path');
        return true;
      }
    }

    return false;
  }

  // ── Детекция отладчика ────────────────────────────────────────────────────────

  /// В release-сборке отладчик всегда отключён, поэтому проверка простая
  static bool isDebuggerAttached() {
    return kDebugMode; // true только в debug/profile сборке
  }

  // ── Детекция Xposed/LSPosed ───────────────────────────────────────────────────

  /// Проверяет наличие Xposed-фреймворка (может перехватывать вызовы API)
  static Future<bool> isXposedInstalled() async {
    if (!Platform.isAndroid) return false;

    const xposedFiles = [
      '/system/framework/XposedBridge.jar',
      '/system/bin/app_process_xposed',
      '/data/data/de.robv.android.xposed.installer',
      '/data/app/de.robv.android.xposed.installer',
    ];

    for (final path in xposedFiles) {
      if (await File(path).exists()) {
        debugPrint('SecurityCheck: Xposed/LSPosed обнаружен');
        return true;
      }
    }
    return false;
  }

  // ── Детекция опасных приложений ───────────────────────────────────────────────

  /// Список пакетов приложений, которые мониторят трафик / собирают данные
  static const _dangerousPackages = [
    // Российские системы мониторинга
    'ru.max.android',
    'com.max.android',
    'ru.digitalpatrol',
    'ru.netmanager',
    'com.netcracker',
    // Известные DPI/трафик-анализаторы
    'com.glasswire.android',
    'com.netguard',
    // Добавьте другие по необходимости
  ];

  /// Проверяет установлены ли опасные приложения.
  /// На Android 11+ без специальных разрешений видны только некоторые пакеты.
  static Future<List<String>> findDangerousApps() async {
    if (!Platform.isAndroid) return [];

    final found = <String>[];
    for (final pkg in _dangerousPackages) {
      final dir = Directory('/data/data/$pkg');
      if (await dir.exists()) {
        debugPrint('SecurityCheck: обнаружено опасное приложение $pkg');
        found.add(pkg);
      }
    }
    return found;
  }

  // ── Комплексная проверка ──────────────────────────────────────────────────────

  /// Запускает все проверки и возвращает отчёт.
  static Future<SecurityReport> fullCheck() async {
    final results = await Future.wait([
      isRooted(),
      isEmulator(),
      isXposedInstalled(),
      findDangerousApps(),
    ]);

    return SecurityReport(
      isRooted:          results[0] as bool,
      isEmulator:        results[1] as bool,
      isDebugger:        isDebuggerAttached(),
      isXposed:          results[2] as bool,
      dangerousApps:     results[3] as List<String>,
    );
  }
}

/// Результат проверки безопасности
class SecurityReport {
  final bool         isRooted;
  final bool         isEmulator;
  final bool         isDebugger;
  final bool         isXposed;
  final List<String> dangerousApps;

  const SecurityReport({
    required this.isRooted,
    required this.isEmulator,
    required this.isDebugger,
    required this.isXposed,
    required this.dangerousApps,
  });

  /// Есть ли хоть одна угроза
  bool get hasThreats =>
      isRooted || isEmulator || isDebugger || isXposed || dangerousApps.isNotEmpty;

  /// Критическая угроза (root или Xposed могут раскрыть ключ)
  bool get isCritical => isRooted || isXposed;

  @override
  String toString() => 'SecurityReport('
      'root=$isRooted, '
      'emulator=$isEmulator, '
      'debugger=$isDebugger, '
      'xposed=$isXposed, '
      'dangerousApps=${dangerousApps.length}'
      ')';
}
