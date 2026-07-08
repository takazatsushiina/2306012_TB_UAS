import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats integer properly to IDR', () {
      final formatted = CurrencyFormatter.format(150000);
      expect(formatted.contains('150.000'), isTrue);
    });

    test('formats zero properly', () {
      final formatted = CurrencyFormatter.format(0);
      expect(formatted.contains('0'), isTrue);
    });
  });
}
