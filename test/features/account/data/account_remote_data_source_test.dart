import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/account/data/datasources/account_remote_data_source.dart';

import '../../../helpers/account_fixtures.dart';
import '../../../helpers/fake_dio_adapter.dart';

const accountId = 42;

FakeHttpClientAdapter fakeAccountServer() {
  return FakeHttpClientAdapter((options) async {
    final path = options.path;
    if (path == 'account/$accountId') return jsonResponse(userJson());
    if (path.endsWith('/favorite/movies') || path.endsWith('/rated/movies')) {
      return jsonResponse(accountPageJson(ratedById: {1: 8.0}));
    }
    if (path == 'account/$accountId/favorite') {
      return jsonResponse({'success': true, 'status_code': 1});
    }
    return statusResponse(404);
  });
}

AccountRemoteDataSource makeDataSource(FakeHttpClientAdapter adapter) {
  return AccountRemoteDataSource(makeTestDio(adapter), accountId);
}

void main() {
  group('AccountRemoteDataSource', () {
    test('getUser asks for the account of the logged in user', () async {
      final adapter = fakeAccountServer();

      final user = await makeDataSource(adapter).getUser();

      expect(adapter.calls, ['GET account/$accountId']);
      expect(user.username, 'alice');
    });

    test('getFavoriteMovies sends the page number (default 1)', () async {
      final adapter = fakeAccountServer();
      final dataSource = makeDataSource(adapter);

      await dataSource.getFavoriteMovies();
      await dataSource.getFavoriteMovies(page: 3);

      expect(
        adapter.calls,
        everyElement('GET account/$accountId/favorite/movies'),
      );
      expect(
        [for (final r in adapter.requests) r.queryParameters['page']],
        [1, 3],
      );
    });

    test('toggleFavoriteMovie posts the movie and the new state', () async {
      final adapter = fakeAccountServer();

      await makeDataSource(adapter)
          .toggleFavoriteMovie(movieId: 7, isFavorite: false);

      expect(adapter.calls, ['POST account/$accountId/favorite']);
      expect(adapter.requests.single.data, {
        'media_type': 'movie',
        'media_id': 7,
        'favorite': false,
      });
    });

    test('getRatedMovies reads the rated list', () async {
      final adapter = fakeAccountServer();

      final list = await makeDataSource(adapter).getRatedMovies();

      expect(adapter.calls, ['GET account/$accountId/rated/movies']);
      expect(list.results.single.rating, 8.0);
    });

    test('HTTP errors are not hidden: they reach the repository', () async {
      final adapter = FakeHttpClientAdapter(
        (options) async => statusResponse(404),
      );

      await expectLater(
        makeDataSource(adapter).getUser(),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status code',
            404,
          ),
        ),
      );
    });
  });
}
