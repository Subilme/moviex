import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/utils/int_extension.dart';

void main() {
  group('IntExtension.formatMoney', () {
    test('zero and negative values show a dash', () {
      expect(0.formatMoney(), '—');
      expect((-5).formatMoney(), '—');
    });

    test('small amounts are shown as they are', () {
      expect(999.formatMoney(), r'$999');
    });

    test('large amounts are shortened', () {
      expect(1000.formatMoney(), r'$1K');
      expect(1000000.formatMoney(), r'$1M');
      expect(1500000.formatMoney(), r'$1.5M');
      expect(2500000000.formatMoney(), r'$2.5B');
    });
  });
}
