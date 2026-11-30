import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/dio_exception_extension.dart';
import 'package:moviex/core/network/failures.dart';

DioException dioError(
  DioExceptionType type, {
  int? statusCode,
  String? statusMessage,
}) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: type,
    response: statusCode == null
        ? null
        : Response<dynamic>(
            requestOptions: options,
            statusCode: statusCode,
            statusMessage: statusMessage,
          ),
  );
}

void main() {
  group('DioException.toFailure', () {
    group('connection problems become NetworkFailure', () {
      const types = [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
      ];
      for (final type in types) {
        test('$type', () {
          expect(dioError(type).toFailure(), isA<NetworkFailure>());
        });
      }
    });

    group('bad responses', () {
      final cases = <int, Matcher>{
        401: isA<UnauthorizedFailure>(),
        404: isA<NotFoundFailure>(),
        429: isA<RateLimitFailure>(),
      };
      cases.forEach((status, matcher) {
        test('HTTP $status', () {
          final error = dioError(
            DioExceptionType.badResponse,
            statusCode: status,
          );
          expect(error.toFailure(), matcher);
        });
      });

      test('other statuses become ServerFailure with the server message', () {
        final failure = dioError(
          DioExceptionType.badResponse,
          statusCode: 502,
          statusMessage: 'Bad Gateway',
        ).toFailure();

        expect(failure, isA<ServerFailure>());
        expect(failure.message, 'Bad Gateway');
      });

      test('a missing status message falls back to the default text', () {
        final failure = dioError(
          DioExceptionType.badResponse,
          statusCode: 500,
        ).toFailure();

        expect(failure, isA<ServerFailure>());
        expect(failure.message, 'Server error');
      });
    });

    test('anything else becomes UnknownFailure', () {
      expect(
        dioError(DioExceptionType.cancel).toFailure(),
        isA<UnknownFailure>(),
      );
    });
  });
}
