import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';

/// Обёртка над [FlutterV2ray] — скрывает детали пакета от остального кода.
///
/// Всё общение с Xray-core происходит здесь.
class VpnService {
  late final FlutterV2ray _v2ray;
  bool _initialized = false;

  /// Колбэк вызывается при каждом изменении статуса VPN
  /// (состояние, скорость, время).
  final void Function(V2RayStatus status) onStatusChanged;

  VpnService({required this.onStatusChanged}) {
    _v2ray = FlutterV2ray(onStatusChanged: onStatusChanged);
  }

  // ── Инициализация ─────────────────────────────────────────────────────────────

  /// Запускает Xray-core внутри приложения.
  /// Безопасно вызывать несколько раз — повторная инициализация игнорируется.
  Future<void> initialize() async {
    if (_initialized) return;

    await _v2ray.initializeV2Ray(
      // Имя ресурса иконки уведомления (только Android)
      notificationIconResourceType: 'mipmap',
      notificationIconResourceName: 'ic_launcher',
    );

    _initialized = true;
    debugPrint('VpnService: Xray-core инициализирован');
  }

  // ── Разрешение ────────────────────────────────────────────────────────────────

  /// Запрашивает разрешение на создание VPN-туннеля.
  ///
  /// На Android показывает системный диалог; на Windows — всегда true.
  Future<bool> requestPermission() async {
    if (!Platform.isAndroid) return true;
    return _v2ray.requestPermission();
  }

  // ── Управление соединением ────────────────────────────────────────────────────

  /// Подключиться, используя vless:// ссылку.
  ///
  /// [flutter_v2ray] парсит URL и генерирует полный JSON-конфиг Xray самостоятельно.
  Future<void> connect(String vlessUrl) async {
    if (!_initialized) await initialize();

    // Встроенный парсер пакета: vless:// → полный конфиг JSON
    final V2RayURL parsed = FlutterV2ray.parseFromURL(vlessUrl);
    final String config = parsed.getFullConfiguration();

    // remark = текст в уведомлении Android — намеренно не упоминает VPN
    await _v2ray.startV2Ray(
      remark: 'Cloud Sync',          // нейтральное имя уведомления
      config: config,
      blockedApps: null,
      bypassSubnets: null,
      proxyOnly: false,
    );

    debugPrint('VpnService: соединение установлено');
  }

  /// Отключиться от VPN.
  Future<void> disconnect() async {
    await _v2ray.stopV2Ray();
    debugPrint('VpnService: stopV2Ray вызван');
  }

  // ── Утилиты ───────────────────────────────────────────────────────────────────

  /// Измерить задержку до сервера в миллисекундах.
  /// Возвращает -1 при ошибке.
  Future<int> getServerDelay(String vlessUrl) async {
    try {
      final V2RayURL parsed = FlutterV2ray.parseFromURL(vlessUrl);
      return await _v2ray.getServerDelay(config: parsed.getFullConfiguration());
    } catch (e) {
      debugPrint('VpnService: ошибка измерения задержки: $e');
      return -1;
    }
  }
}
