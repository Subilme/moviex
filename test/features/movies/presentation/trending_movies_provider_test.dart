import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/features/movies/domain/entities/trending_filter.dart';
import 'package:moviex/features/movies/presentation/discover/providers/trending_movies_provider.dart';

import '../../../helpers/fake_dio_adapter.dart';
import '../../../helpers/fixtures.dart';
import '../../../helpers/test_container.dart';

void main() {
  group('trendingMoviesProvider', () {
    test('loads the movies of the selected filter', () async {
      final adapter = FakeHttpClientAdapter((options) async {
        if (options.path == 'trending/movie/day') {
          return jsonResponse(moviePageJson(ids: [1, 2]));
        }
        return statusResponse(404);
      });
      final container = await makeContainer(dio: makeTestDio(adapter));
      final provider = trendingMoviesProvider(TrendingFilter.day);
      container.listen(
        provider,
        (previous, next) {},
      ); // autoDispose: keep alive

      final movies = await container.read(provider.future);

      expect([for (final m in movies) m.id], [1, 2]);
    });

    test('every filter is loaded and cached separately', () async {
      final adapter = FakeHttpClientAdapter((options) async {
        return switch (options.path) {
          'trending/movie/day' => jsonResponse(moviePageJson(ids: [1])),
          'trending/movie/week' => jsonResponse(moviePageJson(ids: [2])),
          _ => statusResponse(404),
        };
      });
      final container = await makeContainer(dio: makeTestDio(adapter));
      final day = trendingMoviesProvider(TrendingFilter.day);
      final week = trendingMoviesProvider(TrendingFilter.week);
      container
        ..listen(day, (previous, next) {})
        ..listen(week, (previous, next) {});

      final dayMovies = await container.read(day.future);
      final weekMovies = await container.read(week.future);
      await container.read(day.future); // already loaded: no new request

      expect(dayMovies.single.id, 1);
      expect(weekMovies.single.id, 2);
      expect(
        adapter.calls,
        unorderedEquals(['GET trending/movie/day', 'GET trending/movie/week']),
      );
    });

    test('invalidate loads the list again', () async {
      var served = 0;
      final adapter = FakeHttpClientAdapter(
        (options) async => jsonResponse(moviePageJson(ids: [++served])),
      );
      final container = await makeContainer(dio: makeTestDio(adapter));
      final provider = trendingMoviesProvider(TrendingFilter.day);
      container.listen(provider, (previous, next) {});

      final first = await container.read(provider.future);
      container.invalidate(provider);
      final second = await container.read(provider.future);

      expect(first.single.id, 1);
      expect(second.single.id, 2);
      expect(adapter.requests, hasLength(2));
    });

    test('a network error surfaces as a FailureException', () async {
      final adapter = FakeHttpClientAdapter(
        (options) async => throwConnectionError(options),
      );
      final container = await makeContainer(dio: makeTestDio(adapter));
      final provider = trendingMoviesProvider(TrendingFilter.day);
      container.listen(provider, (previous, next) {});

      await expectLater(container.read(provider.future), throwsA(anything));

      final value = container.read(provider);
      expect(value.hasError, isTrue);
      expect(
        value.error,
        isA<FailureException>().having(
          (e) => e.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      );
    });
  });
}
