import '../models/vless_config.dart';

/// Утилиты для парсинга и валидации vless:// ссылок.
///
/// Формат VLESS URL:
///   vless://<uuid>@<host>:<port>?type=tcp&security=reality&pbk=KEY
///          &fp=chrome&sni=SNI&sid=SHORTID&flow=xtls-rprx-vision#Remark
class VlessParser {
  VlessParser._();

  // ── Валидация ────────────────────────────────────────────────────────────────

  /// Возвращает текст ошибки, или null — если ключ корректен.
  static String? validate(String url) {
    if (url.trim().isEmpty) return 'Введите VLESS ключ';
    if (!url.startsWith('vless://')) {
      return 'Ключ должен начинаться с vless://';
    }
    try {
      final cfg = _doParse(url.trim());
      if (cfg.id.isEmpty) return 'Не удалось извлечь UUID';
      if (cfg.address.isEmpty) return 'Не удалось извлечь адрес сервера';
      if (cfg.port <= 0 || cfg.port > 65535) return 'Некорректный порт';
      return null; // всё ок
    } on FormatException catch (e) {
      return 'Неверный формат ключа: ${e.message}';
    } catch (e) {
      return 'Ошибка разбора ключа: $e';
    }
  }

  /// Возвращает true, если ссылка проходит валидацию.
  static bool isValid(String url) => validate(url) == null;

  // ── Парсинг ──────────────────────────────────────────────────────────────────

  /// Парсит vless:// ссылку и возвращает [VlessConfig].
  /// Бросает [FormatException] при ошибке.
  static VlessConfig parse(String url) {
    final error = validate(url);
    if (error != null) throw FormatException(error);
    return _doParse(url.trim());
  }

  // Внутренний парсинг без предварительной валидации
  static VlessConfig _doParse(String url) {
    // Заменяем схему чтобы Uri мог корректно распарсить
    final uri = Uri.parse(url.replaceFirst('vless://', 'https://'));

    final id      = uri.userInfo;
    final address = uri.host;
    final port    = uri.port;

    // Декодируем remark из фрагмента URL
    final remark = uri.fragment.isNotEmpty
        ? Uri.decodeComponent(uri.fragment)
        : '';

    final params      = uri.queryParameters;
    final security    = params['security']   ?? 'none';
    final network     = params['type']       ?? 'tcp';
    final flow        = params['flow']       ?? '';
    final publicKey   = params['pbk'];
    final shortId     = params['sid'];
    final sni         = params['sni'];
    final fingerprint = params['fp'];

    return VlessConfig(
      id: id,
      address: address,
      port: port,
      remark: remark,
      security: security,
      network: network,
      flow: flow,
      publicKey: publicKey,
      shortId: shortId,
      sni: sni,
      fingerprint: fingerprint,
      rawUrl: url,
    );
  }
}
