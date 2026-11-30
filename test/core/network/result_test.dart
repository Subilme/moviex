import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/network/result.dart';

void main() {
  group('Result', () {
    const Result<int> success = Success(42);
    const Result<int> error = Error(NotFoundFailure());

    test('isSuccess and isError tell the two cases apart', () {
      expect(success.isSuccess, isTrue);
      expect(success.isError, isFalse);
      expect(error.isSuccess, isFalse);
      expect(error.isError, isTrue);
    });

    test('when calls only the success branch for Success', () {
      final text = success.when(
        success: (data) => 'data $data',
        error: (failure) => 'failure ${failure.message}',
      );

      expect(text, 'data 42');
    });

    test('when calls only the error branch for Error', () {
      final text = error.when(
        success: (data) => 'data $data',
        error: (failure) => 'failure ${failure.message}',
      );

      expect(text, 'failure Not found');
    });

    test('a Result can be pattern matched exhaustively', () {
      final label = switch (error) {
        Success<int>() => 'ok',
        Error<int>(:final failure) => failure.runtimeType.toString(),
      };

      expect(label, 'NotFoundFailure');
    });
  });
}
