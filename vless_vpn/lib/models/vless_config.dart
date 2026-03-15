/// Модель конфигурации VLESS-соединения.
///
/// Хранит все параметры, извлечённые из vless:// ссылки,
/// и умеет сериализоваться в JSON для сохранения в SharedPreferences.
class VlessConfig {
  /// UUID пользователя
  final String id;

  /// Адрес сервера (IP или домен)
  final String address;

  /// Порт сервера
  final int port;

  /// Название сервера (фрагмент после #)
  final String remark;

  /// Тип безопасности: reality / tls / none
  final String security;

  /// Транспортный протокол: tcp / ws / grpc
  final String network;

  /// Режим потока: xtls-rprx-vision / пустая строка
  final String flow;

  /// Публичный ключ Reality (pbk)
  final String? publicKey;

  /// Короткий идентификатор Reality (sid)
  final String? shortId;

  /// SNI — Server Name Indication
  final String? sni;

  /// Fingerprint TLS-клиента (chrome / firefox / safari / …)
  final String? fingerprint;

  /// Исходная vless:// ссылка (сохраняется для передачи в flutter_v2ray)
  final String rawUrl;

  const VlessConfig({
    required this.id,
    required this.address,
    required this.port,
    required this.remark,
    required this.security,
    required this.network,
    required this.flow,
    this.publicKey,
    this.shortId,
    this.sni,
    this.fingerprint,
    required this.rawUrl,
  });

  /// Отображаемое имя: remark, или host:port если remark пустой
  String get displayName =>
      remark.isNotEmpty ? remark : '$address:$port';

  // ── Сериализация ─────────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
        'id': id,
        'address': address,
        'port': port,
        'remark': remark,
        'security': security,
        'network': network,
        'flow': flow,
        'publicKey': publicKey,
        'shortId': shortId,
        'sni': sni,
        'fingerprint': fingerprint,
        'rawUrl': rawUrl,
      };

  factory VlessConfig.fromJson(Map<String, dynamic> json) => VlessConfig(
        id: (json['id'] as String?) ?? '',
        address: (json['address'] as String?) ?? '',
        port: (json['port'] as int?) ?? 443,
        remark: (json['remark'] as String?) ?? '',
        security: (json['security'] as String?) ?? 'none',
        network: (json['network'] as String?) ?? 'tcp',
        flow: (json['flow'] as String?) ?? '',
        publicKey: json['publicKey'] as String?,
        shortId: json['shortId'] as String?,
        sni: json['sni'] as String?,
        fingerprint: json['fingerprint'] as String?,
        rawUrl: (json['rawUrl'] as String?) ?? '',
      );

  @override
  String toString() =>
      'VlessConfig(address: $address:$port, security: $security, remark: $remark)';
}
