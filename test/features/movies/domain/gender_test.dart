import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/movies/domain/entities/gender.dart';

void main() {
  group('Gender.fromInt', () {
    test('maps the TMDB codes', () {
      expect(Gender.fromInt(0), Gender.unknown);
      expect(Gender.fromInt(1), Gender.female);
      expect(Gender.fromInt(2), Gender.male);
    });

    test('null and unexpected codes are unknown', () {
      expect(Gender.fromInt(null), Gender.unknown);
      expect(Gender.fromInt(3), Gender.unknown);
      expect(Gender.fromInt(-1), Gender.unknown);
    });
  });
}
