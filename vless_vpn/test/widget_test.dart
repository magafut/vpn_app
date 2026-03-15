import 'package:flutter_test/flutter_test.dart';
import 'package:vless_vpn/utils/vless_parser.dart';

void main() {
  group('VlessParser', () {
    const validUrl =
        'vless://12345678-1234-1234-1234-123456789012@1.2.3.4:443'
        '?type=tcp&security=reality&pbk=KEY&fp=chrome&sni=example.com'
        '&sid=abcdef&flow=xtls-rprx-vision#MyServer';

    test('validate returns null for valid URL', () {
      expect(VlessParser.validate(validUrl), isNull);
    });

    test('validate returns error for empty string', () {
      expect(VlessParser.validate(''), isNotNull);
    });

    test('validate returns error for wrong scheme', () {
      expect(VlessParser.validate('vmess://abc'), isNotNull);
    });

    test('parse extracts correct fields', () {
      final cfg = VlessParser.parse(validUrl);
      expect(cfg.address, '1.2.3.4');
      expect(cfg.port, 443);
      expect(cfg.remark, 'MyServer');
      expect(cfg.security, 'reality');
      expect(cfg.flow, 'xtls-rprx-vision');
      expect(cfg.publicKey, 'KEY');
      expect(cfg.sni, 'example.com');
    });

    test('displayName returns remark when non-empty', () {
      final cfg = VlessParser.parse(validUrl);
      expect(cfg.displayName, 'MyServer');
    });
  });
}
