import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/utils/string_extension.dart';

void main() {
  group('StringExtension.countryCodeToFlag', () {
    // A flag emoji is two "regional indicator" characters: A = U+1F1E6, B = ...
    test('converts a country code to a flag', () {
      expect(
        'PT'.countryCodeToFlag(),
        String.fromCharCodes([0x1F1F5, 0x1F1F9]),
      );
      expect(
        'RU'.countryCodeToFlag(),
        String.fromCharCodes([0x1F1F7, 0x1F1FA]),
      );
    });

    test('is case insensitive', () {
      expect('pt'.countryCodeToFlag(), 'PT'.countryCodeToFlag());
    });

    test('an empty string stays empty', () {
      expect(''.countryCodeToFlag(), '');
    });

    test('characters that are not letters are left unchanged', () {
      expect('1-2'.countryCodeToFlag(), '1-2');
    });
  });
}
