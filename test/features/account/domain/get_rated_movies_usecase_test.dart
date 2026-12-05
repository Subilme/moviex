import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/features/account/domain/usecases/get_rated_movies_usecase.dart';

import '../../../helpers/account_fixtures.dart';
import '../../../helpers/fake_dio_adapter.dart';
import '../../../helpers/test_container.dart';

void main() {
  group('ratedProvider', () {
    test('loads the rated movies with their ratings', () async {
      final adapter = FakeHttpClientAdapter((options) async {
        if (options.path == 'account/$testAccountId/rated/movies') {
          return jsonResponse(accountPageJson(ratedById: {1: 9.0, 2: 4.5}));
        }
        return statusResponse(404);
      });
      final container = await makeContainer(dio: makeTestDio(adapter));
      container.listen(ratedProvider, (previous, next) {}); // autoDispose

      final rated = await container.read(ratedProvider.future);

      expect([for (final r in rated) r.movie.id], [1, 2]);
      expect([for (final r in rated) r.rating], [9.0, 4.5]);
    });

    test('a network error surfaces as a FailureException', () async {
      final adapter = FakeHttpClientAdapter(
        (options) async => throwConnectionError(options),
      );
      final container = await makeContainer(dio: makeTestDio(adapter));
      container.listen(ratedProvider, (previous, next) {});

      await expectLater(
        container.read(ratedProvider.future),
        throwsA(anything),
      );

      expect(
        container.read(ratedProvider).error,
        isA<FailureException>().having(
          (e) => e.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      );
    });
  });
}
