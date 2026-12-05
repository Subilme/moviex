import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/network/result.dart';
import 'package:moviex/features/account/data/datasources/account_remote_data_source.dart';
import 'package:moviex/features/account/data/repositories/account_repository_impl.dart';

import '../../../helpers/account_fixtures.dart';
import '../../../helpers/fake_dio_adapter.dart';
import '../../../helpers/result_helpers.dart';
import '../../../helpers/test_container.dart';

AccountRepositoryImpl makeRepository(FakeHttpClientAdapter adapter) {
  return AccountRepositoryImpl(
    AccountRemoteDataSource(makeTestDio(adapter), testAccountId),
  );
}

void main() {
  group('AccountRepositoryImpl.getUser', () {
    test('maps the TMDB account to a User', () async {
      final adapter = FakeHttpClientAdapter((options) async {
        if (options.path == 'account/$testAccountId') {
          return jsonResponse(userJson());
        }
        return statusResponse(404);
      });

      final user = dataOf(await makeRepository(adapter).getUser());

      expect(user.id, 1);
      expect(user.username, 'alice');
      expect(user.name, 'Alice');
      expect(user.description, 'Hello there');
      expect(user.avatarUrl, 'https://image.tmdb.org/t/p/original/avatar.jpg');
      expect(user.language, 'en');
      expect(user.country, 'RU');
    });
  });

  group('AccountRepositoryImpl.getRated', () {
    test('maps every movie together with its rating', () async {
      final adapter = FakeHttpClientAdapter((options) async {
        if (options.path == 'account/$testAccountId/rated/movies') {
          return jsonResponse(accountPageJson(ratedById: {1: 8.5, 2: 6.0}));
        }
        return statusResponse(404);
      });

      final rated = dataOf(await makeRepository(adapter).getRated());

      expect([for (final r in rated) r.movie.id], [1, 2]);
      expect([for (final r in rated) r.rating], [8.5, 6.0]);
    });

    test('nothing rated yet is an empty list, not an error', () async {
      final adapter = FakeHttpClientAdapter(
        (options) async => jsonResponse(accountPageJson()),
      );

      expect(dataOf(await makeRepository(adapter).getRated()), isEmpty);
    });
  });

  // Both methods must turn failures into the same typed `Failure`s.
  final operations =
      <String, Future<Result<Object?>> Function(AccountRepositoryImpl)>{
        'getUser': (repository) => repository.getUser(),
        'getRated': (repository) => repository.getRated(),
      };

  operations.forEach((name, call) {
    group('AccountRepositoryImpl.$name errors', () {
      final statuses = <int, Matcher>{
        401: isA<UnauthorizedFailure>(),
        404: isA<NotFoundFailure>(),
        429: isA<RateLimitFailure>(),
        500: isA<ServerFailure>(),
      };
      statuses.forEach((status, matcher) {
        test('HTTP $status', () async {
          final adapter = FakeHttpClientAdapter(
            (options) async => statusResponse(status),
          );

          final result = await call(makeRepository(adapter));

          expect(failureOf(result), matcher);
        });
      });

      test('no internet', () async {
        final adapter = FakeHttpClientAdapter(
          (options) async => throwConnectionError(options),
        );

        final result = await call(makeRepository(adapter));

        expect(failureOf(result), isA<NetworkFailure>());
      });

      test('unexpected JSON', () async {
        final adapter = FakeHttpClientAdapter(
          (options) async => jsonResponse({'unexpected': true}),
        );

        final result = await call(makeRepository(adapter));

        expect(failureOf(result), isA<UnknownFailure>());
      });
    });
  });
}
