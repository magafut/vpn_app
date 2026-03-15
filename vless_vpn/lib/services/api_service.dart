import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

// ── Модель сессии ─────────────────────────────────────────────────────────────

/// Данные активной VPN-сессии, полученные от бэкенда.
class VpnSession {
  final String   vlessUrl;
  final String   sessionId;
  final DateTime expiresAt;

  const VpnSession({
    required this.vlessUrl,
    required this.sessionId,
    required this.expiresAt,
  });
}

// ── Ошибка API ────────────────────────────────────────────────────────────────

/// Пользовательская ошибка с локализованным текстом.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

// ── Сервис ────────────────────────────────────────────────────────────────────

/// HTTP-клиент для работы с backend API yuldar.online.
///
/// Все методы — статические; создавать экземпляр не требуется.
class ApiService {
  static const _baseUrl = 'https://api.yuldar.online:8443';
  static const _salt    = '9f4a2c8e1b5d7f3a';
  static const _timeout = Duration(seconds: 15);

  // ── Публичные методы ──────────────────────────────────────────────────────

  /// POST /vpn/connect → расшифрованные данные сессии.
  static Future<VpnSession> connect(String token) async {
    final response = await _post('/vpn/connect', token: token);
    final body     = _parseJson(response);

    final userId  = (body['user_id']  as String?) ?? '';
    final dataB64 = body['data']      as String?;
    if (dataB64 == null) throw const ApiException('Неверный ответ сервера');

    final payload = await _decryptPayload(
      token:   token,
      userId:  userId,
      dataB64: dataB64,
    );

    final vlessUrl  = payload['vless_url']  as String?;
    final sessionId = payload['session_id'] as String?;
    if (vlessUrl == null || sessionId == null) {
      throw const ApiException('Неверный формат ответа сервера');
    }

    DateTime expiresAt;
    try {
      final raw = payload['expires_at'] as String?;
      expiresAt = raw != null
          ? DateTime.parse(raw)
          : DateTime.now().add(const Duration(hours: 1));
    } catch (_) {
      expiresAt = DateTime.now().add(const Duration(hours: 1));
    }

    return VpnSession(
      vlessUrl:  vlessUrl,
      sessionId: sessionId,
      expiresAt: expiresAt,
    );
  }

  /// POST /vpn/ping — keepalive каждые 2 минуты.
  /// Ошибки подавляются, чтобы не прерывать работу VPN.
  static Future<void> ping({
    required String token,
    required String sessionId,
  }) async {
    try {
      await _post('/vpn/ping', token: token, sessionId: sessionId);
    } catch (e) {
      debugPrint('ApiService: ping failed: $e');
    }
  }

  /// POST /vpn/disconnect — уведомить сервер об отключении.
  /// Ошибки подавляются.
  static Future<void> disconnect({
    required String token,
    required String sessionId,
  }) async {
    try {
      await _post('/vpn/disconnect', token: token, sessionId: sessionId);
    } catch (e) {
      debugPrint('ApiService: disconnect notify failed: $e');
    }
  }

  // ── Приватные: HTTP ───────────────────────────────────────────────────────

  static Future<http.Response> _post(
    String path, {
    required String  token,
    String?          sessionId,
  }) async {
    final uri     = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{
      'X-App-Token': token,
      'Content-Type': 'application/json',
      if (sessionId != null) 'X-Session-Id': sessionId,
    };

    final response = await http
        .post(uri, headers: headers)
        .timeout(_timeout);

    _checkStatus(response);
    return response;
  }

  static void _checkStatus(http.Response r) {
    switch (r.statusCode) {
      case 200:
      case 204:
        return;
      case 401:
        throw const ApiException(
            'Неверный токен. Проверьте личный кабинет');
      case 402:
        throw const ApiException(
            'Подписка истекла. Продлите на yuldar.online');
      case 429:
        throw const ApiException(
            'Превышен лимит устройств. Отключите другое устройство в личном кабинете');
      case 503:
        throw const ApiException(
            'Сервер временно недоступен. Попробуйте позже');
      default:
        throw ApiException('Ошибка сервера: ${r.statusCode}');
    }
  }

  static Map<String, dynamic> _parseJson(http.Response r) {
    try {
      return jsonDecode(r.body) as Map<String, dynamic>;
    } catch (_) {
      throw const ApiException('Не удалось прочитать ответ сервера');
    }
  }

  // ── Приватные: криптография ───────────────────────────────────────────────

  /// Расшифровать AES-256-GCM payload.
  ///
  /// Формат `dataB64`: base64( nonce[12] + ciphertext + tag[16] )
  ///
  /// Ключ = SHA-256( token:userId:YYYYMMDDHHMM(UTC):SALT )
  /// Пробуем текущую минуту и -1 мин на случай граничного перехода.
  static Future<Map<String, dynamic>> _decryptPayload({
    required String token,
    required String userId,
    required String dataB64,
  }) async {
    // Нормализация base64 (URL-safe / пробелы)
    final normalized = dataB64.trim()
        .replaceAll('-', '+')
        .replaceAll('_', '/');
    final raw = base64.decode(normalized);

    if (raw.length < 29) { // 12 nonce + 1 data + 16 tag минимум
      throw const ApiException('Повреждённые данные от сервера');
    }

    final nonce      = Uint8List.fromList(raw.sublist(0, 12));
    final ciphertext = Uint8List.fromList(raw.sublist(12, raw.length - 16));
    final tag        = Uint8List.fromList(raw.sublist(raw.length - 16));

    // Пробуем текущую и предыдущую минуту
    for (final offsetMin in [0, -1, 1]) {
      try {
        final key       = _deriveKey(token, userId, offsetMinutes: offsetMin);
        final plaintext = await _aesGcmDecrypt(
          key:        key,
          nonce:      nonce,
          ciphertext: ciphertext,
          mac:        tag,
        );
        return jsonDecode(utf8.decode(plaintext)) as Map<String, dynamic>;
      } catch (_) {
        // Следующий офсет
      }
    }

    throw const ApiException(
        'Ошибка расшифровки. Проверьте время на устройстве');
  }

  static List<int> _deriveKey(
    String token,
    String userId, {
    int offsetMinutes = 0,
  }) {
    final now = DateTime.now().toUtc().add(Duration(minutes: offsetMinutes));
    final ts  = '${now.year.toString().padLeft(4, '0')}'
                '${now.month.toString().padLeft(2, '0')}'
                '${now.day.toString().padLeft(2, '0')}'
                '${now.hour.toString().padLeft(2, '0')}'
                '${now.minute.toString().padLeft(2, '0')}';
    final input = '$token:$userId:$ts:$_salt';
    return sha256.convert(utf8.encode(input)).bytes;
  }

  static Future<List<int>> _aesGcmDecrypt({
    required List<int>  key,
    required Uint8List  nonce,
    required Uint8List  ciphertext,
    required Uint8List  mac,
  }) async {
    final algorithm = AesGcm.with256bits();
    final secretKey = SecretKey(key);
    final secretBox = SecretBox(
      ciphertext,
      nonce: nonce,
      mac: Mac(mac),
    );
    return algorithm.decrypt(secretBox, secretKey: secretKey);
  }
}
