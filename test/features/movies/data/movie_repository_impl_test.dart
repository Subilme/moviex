import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/features/movies/data/datasources/movie_remote_data_source.dart';
import 'package:moviex/features/movies/data/repositories/movie_repository_impl.dart';
import 'package:moviex/features/movies/domain/entities/trending_filter.dart';

import '../../../helpers/fake_dio_adapter.dart';
import '../../../helpers/fixtures.dart';
import '../../../helpers/result_helpers.dart';

MovieRepositoryImpl makeRepository(FakeHttpClientAdapter adapter) {
  return MovieRepositoryImpl(MovieRemoteDataSource(makeTestDio(adapter)));
}

void main() {
  group('MovieRepositoryImpl.getPopular', () {
    test('maps the JSON page to a MoviePage', () async {
      final adapter = FakeHttpClientAdapter((options) async {
        if (options.path == 'movie/popular') {
          return jsonResponse(
            moviePageJson(page: 1, totalPages: 3, ids: [10, 20]),
          );
        }
        return statusResponse(404);
      });

      final page = dataOf(await makeRepository(adapter).getPopular());

      expect([for (final m in page.movies) m.id], [10, 20]);
      expect(page.movies.first.title, 'Movie 10');
      expect(page.page, 1);
      expect(page.totalPages, 3);
      expect(page.hasMore, isTrue);
    });

    test('sends the requested page number', () async {
      final adapter = FakeHttpClientAdapter(
        (options) async => jsonResponse(moviePageJson(page: 2, totalPages: 2)),
      );

      final page = dataOf(await makeRepository(adapter).getPopular(page: 2));

      expect(adapter.requests.single.queryParameters['page'], 2);
      expect(page.hasMore, isFalse); // page 2 of 2
    });

    group('HTTP errors become typed failures', () {
      final cases = <int, Matcher>{
        401: isA<UnauthorizedFailure>(),
        404: isA<NotFoundFailure>(),
        429: isA<RateLimitFailure>(),
        500: isA<ServerFailure>(),
      };
      cases.forEach((status, matcher) {
        test('HTTP $status', () async {
          final adapter = FakeHttpClientAdapter(
            (options) async => statusResponse(status),
          );

          final result = await makeRepository(adapter).getPopular();

          expect(failureOf(result), matcher);
        });
      });
    });

    test('no internet becomes NetworkFailure', () async {
      final adapter = FakeHttpClientAdapter(
        (options) async => throwConnectionError(options),
      );

      final result = await makeRepository(adapter).getPopular();

      expect(failureOf(result), isA<NetworkFailure>());
    });

    test('a response with unexpected JSON becomes UnknownFailure', () async {
      final adapter = FakeHttpClientAdapter(
        (options) async => jsonResponse({'unexpected': true}),
      );

      final result = await makeRepository(adapter).getPopular();

      expect(failureOf(result), isA<UnknownFailure>());
    });
  });

  group('MovieRepositoryImpl.getTrending', () {
    test('requests the path of the selected filter', () async {
      final adapter = FakeHttpClientAdapter(
        (options) async => jsonResponse(moviePageJson(ids: [1])),
      );
      final repository = makeRepository(adapter);

      dataOf(await repository.getTrending(TrendingFilter.day));
      dataOf(await repository.getTrending(TrendingFilter.week));

      expect(adapter.calls, [
        'GET trending/movie/day',
        'GET trending/movie/week',
      ]);
    });
  });

  group('MovieRepositoryImpl.getMovieDetails', () {
    test('maps details and asks TMDB for videos and credits', () async {
      final adapter = FakeHttpClientAdapter((options) async {
        if (options.path == 'movie/550') {
          return jsonResponse({
            ...movieJson(550, title: 'Fight Club'),
            'runtime': 139,
            'genres': [
              {'id': 18, 'name': 'Drama'},
            ],
            // TMDB wraps the list in {"results": [...]}; MovieDto flattens it.
            'videos': {'results': <Object>[]},
          });
        }
        return statusResponse(404);
      });

      final movie = dataOf(await makeRepository(adapter).getMovieDetails(550));

      expect(movie.title, 'Fight Club');
      expect(movie.runtime, 139);
      expect(movie.genres.single.name, 'Drama');
      expect(movie.trailer, isNull);
      expect(
        adapter.requests.single.queryParameters['append_to_response'],
        'videos,credits',
      );
    });

    test('an unknown movie becomes NotFoundFailure', () async {
      final adapter = FakeHttpClientAdapter(
        (options) async => statusResponse(404),
      );

      final result = await makeRepository(adapter).getMovieDetails(1);

      expect(failureOf(result), isA<NotFoundFailure>());
    });
  });
}
