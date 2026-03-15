import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';

import '../models/vless_config.dart';
import '../services/api_service.dart';
import '../services/vpn_service.dart';
import '../utils/vless_parser.dart';

// ── Состояния подключения ─────────────────────────────────────────────────────

enum VpnConnectionState {
  disconnected,
  connecting,
  connected,
}

// ── Провайдер ─────────────────────────────────────────────────────────────────

/// Управляет жизненным циклом VPN.
///
/// Токен хранится в [FlutterSecureStorage] (Android Keystore AES-256).
/// При подключении обращается к API yuldar.online, получает зашифрованный
/// vless:// URL, расшифровывает и передаёт в [VpnService].
/// Каждые 2 минуты отправляет keepalive-пинг на сервер.
class VpnProvider extends ChangeNotifier {

  // Зашифрованное хранилище (Android Keystore / iOS Keychain)
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      resetOnError: false,
    ),
  );

  // Ключ хранения — намеренно не упоминает VPN или токен
  static const _keyToken = 'cs_cfg';

  // ── Состояние ────────────────────────────────────────────────────────────────

  VpnConnectionState _connectionState = VpnConnectionState.disconnected;

  /// Конфиг для отображения в UI.
  /// Заполняется после успешного подключения из vlessUrl, полученного от API.
  VlessConfig? _config;

  VpnService?  _service;

  String  _token         = '';
  String? _sessionId;
  Timer?  _pingTimer;

  String  _statusText     = 'Отключено';
  String  _uploadSpeed    = '0 B/s';
  String  _downloadSpeed  = '0 B/s';
  String  _connectionTime = '00:00:00';
  String? _errorMessage;

  // ── Геттеры ──────────────────────────────────────────────────────────────────

  VpnConnectionState get connectionState => _connectionState;
  VlessConfig?       get config          => _config;
  String             get statusText      => _statusText;
  String             get uploadSpeed     => _uploadSpeed;
  String             get downloadSpeed   => _downloadSpeed;
  String             get connectionTime  => _connectionTime;
  String?            get errorMessage    => _errorMessage;
  String             get token           => _token;

  bool get isConnected    => _connectionState == VpnConnectionState.connected;
  bool get isConnecting   => _connectionState == VpnConnectionState.connecting;
  bool get isDisconnected => _connectionState == VpnConnectionState.disconnected;

  /// true когда есть сохранённый токен
  bool get hasConfig      => _token.isNotEmpty;

  // ── Инициализация ─────────────────────────────────────────────────────────────

  Future<void> init() async {
    await _loadToken();
    _initService();
  }

  void _initService() {
    _service = VpnService(onStatusChanged: _onV2RayStatus);
    _service!.initialize().catchError((e) {
      debugPrint('VpnProvider: ошибка инициализации сервиса: $e');
    });
  }

  // ── Обработка статуса flutter_v2ray ──────────────────────────────────────────

  String _formatSpeed(int bytesPerSec) {
    if (bytesPerSec < 1024) return '$bytesPerSec B/s';
    if (bytesPerSec < 1024 * 1024) {
      return '${(bytesPerSec / 1024).toStringAsFixed(1)} KB/s';
    }
    return '${(bytesPerSec / (1024 * 1024)).toStringAsFixed(1)} MB/s';
  }

  void _onV2RayStatus(V2RayStatus status) {
    _uploadSpeed    = _formatSpeed(status.uploadSpeed);
    _downloadSpeed  = _formatSpeed(status.downloadSpeed);
    _connectionTime = status.duration;

    switch (status.state) {
      case 'CONNECTED':
        _connectionState = VpnConnectionState.connected;
        _statusText      = 'Подключено';
        _errorMessage    = null;
        break;
      case 'CONNECTING':
        _connectionState = VpnConnectionState.connecting;
        _statusText      = 'Подключение...';
        break;
      default:
        _connectionState = VpnConnectionState.disconnected;
        _statusText      = 'Отключено';
        _resetStats();
        _stopPingTimer();
        break;
    }
    notifyListeners();
  }

  // ── Публичные методы ─────────────────────────────────────────────────────────

  Future<void> toggleConnection() async {
    if (isConnected)         await disconnect();
    else if (isDisconnected) await connect();
  }

  Future<void> connect() async {
    if (_token.isEmpty)   { _setError('Сначала добавьте токен'); return; }
    if (_service == null) { _setError('Сервис не инициализирован'); return; }

    try {
      _connectionState = VpnConnectionState.connecting;
      _statusText      = 'Подключение...';
      _errorMessage    = null;
      notifyListeners();

      // Запрашиваем разрешение VPN-туннеля (Android)
      final ok = await _service!.requestPermission();
      if (!ok) {
        _connectionState = VpnConnectionState.disconnected;
        _statusText      = 'Отключено';
        _setError('Разрешение отклонено');
        return;
      }

      // Получаем vless:// URL от бэкенда yuldar.online
      final session  = await ApiService.connect(_token);
      _sessionId     = session.sessionId;

      // Парсим для отображения в UI (не критично, если не удалось)
      try {
        _config = VlessParser.parse(session.vlessUrl);
      } catch (_) {
        _config = null;
      }

      // Запускаем Xray VPN-туннель
      await _service!.connect(session.vlessUrl);

      // Keepalive каждые 2 минуты
      _startPingTimer();

    } catch (e) {
      _connectionState = VpnConnectionState.disconnected;
      _statusText      = 'Ошибка';
      _setError(e.toString());
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    _stopPingTimer();

    // Уведомляем бэкенд об отключении
    if (_sessionId != null && _token.isNotEmpty) {
      await ApiService.disconnect(token: _token, sessionId: _sessionId!);
    }

    // Останавливаем Xray
    try {
      await _service?.disconnect();
    } catch (e) {
      debugPrint('VpnProvider: ошибка stopV2Ray: $e');
    }

    _sessionId       = null;
    _config          = null;
    _connectionState = VpnConnectionState.disconnected;
    _statusText      = 'Отключено';
    _resetStats();
    notifyListeners();
  }

  /// Сохранить App Token в Android Keystore.
  /// Возвращает null при успехе, строку ошибки при неудаче.
  Future<String?> saveToken(String token) async {
    token = token.trim();
    if (token.isEmpty) return 'Токен не может быть пустым';

    if (isConnected) await disconnect();

    try {
      _token        = token;
      _errorMessage = null;
      await _storage.write(key: _keyToken, value: token);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Ошибка сохранения: $e';
    }
  }

  /// Удалить сохранённый токен.
  Future<void> deleteConfig() async {
    if (isConnected) await disconnect();
    _token  = '';
    _config = null;
    await _storage.delete(key: _keyToken);
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> autoConnectIfNeeded({required bool autoConnect}) async {
    if (autoConnect && hasConfig) await connect();
  }

  // ── Keepalive timer ───────────────────────────────────────────────────────────

  void _startPingTimer() {
    _stopPingTimer();
    _pingTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      if (_sessionId != null && _token.isNotEmpty) {
        ApiService.ping(token: _token, sessionId: _sessionId!);
      }
    });
  }

  void _stopPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = null;
  }

  // ── Загрузка токена ───────────────────────────────────────────────────────────

  Future<void> _loadToken() async {
    try {
      final stored = await _storage.read(key: _keyToken);
      if (stored == null || stored.isEmpty) return;

      // Удаляем старый vless:// или JSON (несовместимый формат)
      if (stored.startsWith('vless://') || stored.startsWith('{')) {
        debugPrint('VpnProvider: удаляем устаревший формат ключа');
        await _storage.delete(key: _keyToken);
        return;
      }

      _token = stored;
      notifyListeners();
    } catch (e) {
      debugPrint('VpnProvider: ошибка загрузки токена: $e');
    }
  }

  // ── Приватные утилиты ────────────────────────────────────────────────────────

  void _resetStats() {
    _uploadSpeed    = '0 B/s';
    _downloadSpeed  = '0 B/s';
    _connectionTime = '00:00:00';
  }

  void _setError(String msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopPingTimer();
    _service?.disconnect();
    super.dispose();
  }
}
