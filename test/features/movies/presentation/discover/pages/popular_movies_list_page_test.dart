import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/network/result.dart';
import 'package:moviex/core/theme/app_theme.dart';
import 'package:moviex/core/widgets/empty_state_view.dart';
import 'package:moviex/core/widgets/movie_card.dart';
import 'package:moviex/features/movies/data/repositories/movie_repository_impl.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/domain/entities/movie_page.dart';
import 'package:moviex/features/movies/domain/entities/trending_filter.dart';
import 'package:moviex/features/movies/domain/repositories/movie_repository.dart';
import 'package:moviex/features/movies/presentation/discover/pages/popular_movies_list_page.dart';
import 'package:moviex/features/movies/presentation/discover/providers/popular_movies_notifier.dart';

import '../../../../../helpers/fake_favorites_notifier.dart';
import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_async.dart';
import '../../../../../helpers/screen_size.dart';
import '../../../../../helpers/stub_network_images.dart';

// The page and the notifier are real, only the repository is fake.
// A spinner animates forever: use `pumpAsync()` while one is on screen.

class _FakeMovieRepository implements MovieRepository {
  late Future<Result<MoviePage>> Function(int page) onPopular;

  /// Page numbers the app asked for, in order.
  final List<int> requested = [];

  @override
  Future<Result<MoviePage>> getPopular({int page = 1}) {
    requested.add(page);
    return onPopular(page);
  }

  @override
  Future<Result<List<Movie>>> getTrending(TrendingFilter filter) =>
      throw UnimplementedError();

  @override
  Future<Result<Movie>> getMovieDetails(int movieId) =>
      throw UnimplementedError();
}

Result<MoviePage> _page(List<int> ids, {int page = 1, int totalPages = 1}) =>
    Success(
      MoviePage(
        movies: [for (final id in ids) testMovie(id)],
        page: page,
        totalPages: totalPages,
        totalResults: ids.length * totalPages,
      ),
    );

/// Enough movies to make the grid much taller than the screen.
final _manyIds = [for (var i = 1; i <= 20; i++) i];

void main() {
  late _FakeMovieRepository repository;
  late FavoritesHarness favorites;

  setUp(() {
    repository = _FakeMovieRepository();
    favorites = FavoritesHarness();
  });

  Future<void> pumpPage(WidgetTester tester, {double width = 440}) async {
    useScreen(tester, width: width, height: 800);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => PopularMoviesListPage()),
        GoRoute(
          path: '/movies/:movieId',
          builder: (_, state) =>
              Text('details ${state.pathParameters['movieId']}'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          favorites.override,
          movieRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(theme: appTheme, routerConfig: router),
      ),
    );
    await tester.pumpAsync();
  }

  PopularMoviesNotifier notifierOf(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.byType(PopularMoviesListPage)),
      ).read(popularMoviesNotifierProvider.notifier);

  Future<void> scrollToBottom(WidgetTester tester) async {
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
    await tester.pumpAsync();
  }

  group('PopularMoviesListPage', () {
    testWidgets('shows a spinner during the first load', (tester) async {
      final response = Completer<Result<MoviePage>>();
      repository.onPopular = (_) => response.future;

      await pumpPage(tester);

      expect(find.text('Popular'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgetsWithStubbedImages('shows the movies of the first page', (
      tester,
    ) async {
      repository.onPopular = (_) async => _page([1, 2]);

      await pumpPage(tester);

      expect(find.byType(MovieCard), findsNWidgets(2));
      expect(find.text('Movie 2'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    for (final textScale in [1.0, 2.0]) {
      testWidgetsWithStubbedImages(
        'cards fit a 360 wide screen at text scale $textScale',
        (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          repository.onPopular = (_) async => _page([1, 2]);

          await pumpPage(tester, width: 360);

          expect(find.byType(MovieCard), findsNWidgets(2));
          // A RenderFlex overflow is reported as an exception.
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('the empty state can be refreshed', (tester) async {
      repository.onPopular = (_) async => _page([]);
      await pumpPage(tester);
      expect(find.byType(EmptyStateView), findsOneWidget);
      expect(find.text('No popular movies'), findsOneWidget);

      await tester.tap(find.text('Refresh'));
      await tester.pumpAsync();

      expect(repository.requested, [1, 1]);
    });

    testWidgetsWithStubbedImages('an error can be retried', (tester) async {
      repository.onPopular = (_) async => const Error(NetworkFailure());
      await pumpPage(tester);
      expect(find.text('No internet connection'), findsOneWidget);

      repository.onPopular = (_) async => _page([1]);
      await tester.tap(find.text('Refresh'));
      await tester.pumpAsync();

      expect(find.text('Movie 1'), findsOneWidget);
      expect(find.text('No internet connection'), findsNothing);
    });

    testWidgetsWithStubbedImages('tapping a card opens its details', (
      tester,
    ) async {
      repository.onPopular = (_) async => _page([1, 2]);
      await pumpPage(tester);

      await tester.tap(find.text('Movie 2'));
      await tester.pumpAndSettle();

      expect(find.text('details 2'), findsOneWidget);
    });

    testWidgetsWithStubbedImages('scrolling near the end loads page 2 once', (
      tester,
    ) async {
      final second = Completer<Result<MoviePage>>();
      repository.onPopular = (page) => page == 1
          ? Future.value(_page(_manyIds, totalPages: 2))
          : second.future;
      await pumpPage(tester);

      await scrollToBottom(tester);
      await scrollToBottom(tester);

      expect(repository.requested, [1, 2]);
      expect(
        find.byType(CircularProgressIndicator, skipOffstage: false),
        findsOneWidget,
      );

      second.complete(_page([21], page: 2, totalPages: 2));
      await tester.pumpAsync();
      await scrollToBottom(tester);

      expect(find.text('Movie 21'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(repository.requested, [1, 2]);
    });

    testWidgetsWithStubbedImages('a small scroll does not load more', (
      tester,
    ) async {
      repository.onPopular = (_) async => _page(_manyIds, totalPages: 2);
      await pumpPage(tester);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -100));
      await tester.pumpAsync();

      expect(repository.requested, [1]);
    });

    testWidgetsWithStubbedImages('the last page does not load more', (
      tester,
    ) async {
      repository.onPopular = (_) async => _page(_manyIds);
      await pumpPage(tester);

      await scrollToBottom(tester);

      expect(repository.requested, [1]);
    });

    testWidgetsWithStubbedImages('a failed next page can be retried', (
      tester,
    ) async {
      // Short list: the footer is on screen without scrolling.
      repository.onPopular = (page) async => page == 1
          ? _page([1, 2], totalPages: 2)
          : const Error(NetworkFailure());
      await pumpPage(tester);
      await notifierOf(tester).loadMore();
      await tester.pumpAsync();

      expect(find.text('No internet connection'), findsOneWidget);
      expect(find.byType(MovieCard), findsNWidgets(2));

      repository.onPopular = (_) async => _page([3], page: 2, totalPages: 2);
      await tester.tap(find.text('Try again'));
      await tester.pumpAsync();

      expect(find.text('Movie 3'), findsOneWidget);
      expect(find.text('No internet connection'), findsNothing);
      expect(repository.requested, [1, 2, 2]);
    });

    testWidgetsWithStubbedImages('pull to refresh reloads the first page', (
      tester,
    ) async {
      repository.onPopular = (_) async => _page(_manyIds, totalPages: 2);
      await pumpPage(tester);

      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(repository.requested, [1, 1]);
    });
  });
}
