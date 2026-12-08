import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/features/movies/presentation/discover/providers/popular_movies_notifier.dart';

import '../../../helpers/fake_dio_adapter.dart';
import '../../../helpers/fixtures.dart';
import '../../../helpers/test_container.dart';

/// A fake TMDB with [totalPages] pages of [pageSize] movies.
/// Page `n` holds the ids `(n-1)*pageSize + 1 ...`. Pages from [failFromPage]
/// on answer with HTTP 500.
FakeHttpClientAdapter popularServer({
  int totalPages = 3,
  int pageSize = 2,
  int? failFromPage,
}) {
  return FakeHttpClientAdapter((options) async {
    if (options.path != 'movie/popular') return statusResponse(404);

    final page = options.queryParameters['page'] as int;
    if (failFromPage != null && page >= failFromPage) {
      return statusResponse(500);
    }
    final ids = [for (var i = 1; i <= pageSize; i++) (page - 1) * pageSize + i];
    return jsonResponse(
      moviePageJson(page: page, totalPages: totalPages, ids: ids),
    );
  });
}

void main() {
  group('PopularMoviesNotifier', () {
    test('loads the first page on build', () async {
      final adapter = popularServer();
      final container = await makeContainer(dio: makeTestDio(adapter));

      final state = await container.read(popularMoviesNotifierProvider.future);

      expect([for (final m in state.movies) m.id], [1, 2]);
      expect(state.page, 1);
      expect(state.hasMore, isTrue);
      expect(state.isLoadingMore, isFalse);
    });

    test('loadMore appends the next page', () async {
      final adapter = popularServer();
      final container = await makeContainer(dio: makeTestDio(adapter));
      await container.read(popularMoviesNotifierProvider.future);

      await container.read(popularMoviesNotifierProvider.notifier).loadMore();

      final state = container.read(popularMoviesNotifierProvider).requireValue;
      expect([for (final m in state.movies) m.id], [1, 2, 3, 4]);
      expect(state.page, 2);
      expect(state.isLoadingMore, isFalse);
    });

    test('loadMore does nothing on the last page', () async {
      final adapter = popularServer(totalPages: 1);
      final container = await makeContainer(dio: makeTestDio(adapter));
      final state = await container.read(popularMoviesNotifierProvider.future);
      expect(state.hasMore, isFalse);

      await container.read(popularMoviesNotifierProvider.notifier).loadMore();

      expect(adapter.requests, hasLength(1)); // only the initial request
    });

    test('a failed loadMore keeps the list and reports the error', () async {
      final adapter = popularServer(failFromPage: 2);
      final container = await makeContainer(dio: makeTestDio(adapter));
      await container.read(popularMoviesNotifierProvider.future);

      await container.read(popularMoviesNotifierProvider.notifier).loadMore();

      final state = container.read(popularMoviesNotifierProvider).requireValue;
      expect([for (final m in state.movies) m.id], [1, 2]);
      expect(state.page, 1);
      expect(state.isLoadingMore, isFalse);
      expect(state.loadMoreError, isA<ServerFailure>());
    });

    test('a second loadMore is ignored while the first one runs', () async {
      final adapter = popularServer();
      final container = await makeContainer(dio: makeTestDio(adapter));
      await container.read(popularMoviesNotifierProvider.future);
      final notifier = container.read(popularMoviesNotifierProvider.notifier);

      await Future.wait([notifier.loadMore(), notifier.loadMore()]);

      expect(adapter.requests, hasLength(2));
      final state = container.read(popularMoviesNotifierProvider).requireValue;
      expect([for (final m in state.movies) m.id], [1, 2, 3, 4]);
    });

    test('a successful retry clears the loadMore error', () async {
      var failNextPage = true;
      final adapter = FakeHttpClientAdapter((options) async {
        final page = options.queryParameters['page'] as int;
        if (page == 2 && failNextPage) return statusResponse(500);
        return jsonResponse(
          moviePageJson(page: page, totalPages: 2, ids: [page]),
        );
      });
      final container = await makeContainer(dio: makeTestDio(adapter));
      await container.read(popularMoviesNotifierProvider.future);
      final notifier = container.read(popularMoviesNotifierProvider.notifier);
      await notifier.loadMore();

      failNextPage = false;
      await notifier.loadMore();

      final state = container.read(popularMoviesNotifierProvider).requireValue;
      expect([for (final m in state.movies) m.id], [1, 2]);
      expect(state.loadMoreError, isNull);
      expect(state.hasMore, isFalse);
    });

    test('a failed first load surfaces a FailureException', () async {
      final adapter = FakeHttpClientAdapter(
        (options) async => statusResponse(404),
      );
      final container = await makeContainer(dio: makeTestDio(adapter));

      await expectLater(
        container.read(popularMoviesNotifierProvider.future),
        throwsA(anything),
      );

      // The provider keeps the original error in its state.
      final value = container.read(popularMoviesNotifierProvider);
      expect(value.hasError, isTrue);
      expect(
        value.error,
        isA<FailureException>().having(
          (e) => e.failure,
          'failure',
          isA<NotFoundFailure>(),
        ),
      );
    });
  });
}
