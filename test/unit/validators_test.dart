import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email validation', () {
      expect(Validators.email('test@example.com'), isNull);
      expect(Validators.email('invalid-email'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('password validation', () {
      expect(Validators.password('password123'), isNull);
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password(''), isNotNull);
    });
  });
}
