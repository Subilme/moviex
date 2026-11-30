import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';

void main() {
  group('Failure default messages', () {
    final cases = <Failure, String>{
      const ServerFailure(): 'Server error',
      const NetworkFailure(): 'No internet connection',
      const CacheFailure(): 'Cache error',
      const UnauthorizedFailure(): 'Unauthorized',
      const NotFoundFailure(): 'Not found',
      const RateLimitFailure(): 'Rate limit error',
      const UnknownFailure(): 'Unknown error',
    };
    cases.forEach((failure, message) {
      test(failure.runtimeType.toString(), () {
        expect(failure.message, message);
      });
    });

    test('a custom message replaces the default', () {
      expect(const ServerFailure('Bad Gateway').message, 'Bad Gateway');
    });
  });

  group('FailureException', () {
    test('keeps the failure and shows its message', () {
      const failure = NetworkFailure();
      const exception = FailureException(failure);

      expect(exception.failure, same(failure));
      expect(exception.toString(), 'No internet connection');
    });

    test('can be thrown and caught as an Exception', () {
      expect(
        () => throw const FailureException(NotFoundFailure()),
        throwsA(isA<Exception>()),
      );
    });
  });
}
