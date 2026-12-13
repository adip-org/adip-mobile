import 'package:adip_mobile/core/widgets/fw_phone_field.dart';
import 'package:flutter_test/flutter_test.dart';

String type(String input, [String old = '']) => EthiopianMobileFormatter()
    .formatEditUpdate(
      TextEditingValue(text: old),
      TextEditingValue(text: input),
    )
    .text;

void main() {
  group('EthiopianMobileFormatter', () {
    test('groups 9 digits as 911 223 344', () {
      expect(type('911223344'), '911 223 344');
      expect(type('7112'), '711 2');
    });

    test('refuses a first digit other than 9 or 7', () {
      expect(type('8', ''), '');
      expect(type('5123', ''), '');
    });

    test('drops letters and symbols', () {
      expect(type('9a1-1(2)'), '911 2');
    });

    test('caps at 9 digits', () {
      expect(type('9112233445566'), '911 223 344');
    });

    test('pasting 0911… or +251911… keeps only the 9 digits after +251', () {
      expect(type('0911223344'), '911 223 344');
      expect(type('+251911223344'), '911 223 344');
      expect(type('251711223344'), '711 223 344');
    });
  });

  group('EthiopianMobile', () {
    test('e164 returns +2519… / +2517… only for complete numbers', () {
      expect(EthiopianMobile.e164('911 223 344'), '+251911223344');
      expect(EthiopianMobile.e164('711 223 344'), '+251711223344');
      expect(EthiopianMobile.e164('911 223 34'), isNull);
      expect(EthiopianMobile.e164('811 223 344'), isNull);
    });
  });
}
