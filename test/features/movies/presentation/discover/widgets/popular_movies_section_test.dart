import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/widgets/empty_state_view.dart';
import 'package:moviex/core/widgets/error_view.dart';
import 'package:moviex/core/widgets/movie_card.dart';
import 'package:moviex/core/widgets/skeleton_loader/list_skeleton_loader.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/presentation/discover/providers/popular_movies_notifier.dart';
import 'package:moviex/features/movies/presentation/discover/widgets/popular_movies_section.dart';

import '../../../../../helpers/fake_favorites_notifier.dart';
import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/future_harness.dart';
import '../../../../../helpers/pump_app.dart';
import '../../../../../helpers/pump_async.dart';

// While loading, the skeleton animates forever: use `pump()`, not
// `pumpAndSettle()`.

void main() {
  late FavoritesHarness favorites;
  late FutureHarness<List<Movie>> popular;
  late List<int> taps;
  late int seeAllCalls;

  setUp(() {
    favorites = FavoritesHarness();
    popular = FutureHarness<List<Movie>>();
    taps = [];
    seeAllCalls = 0;
  });

  Future<void> pumpSection(WidgetTester tester) => pumpApp(
    tester,
    PopularMoviesSection(onMovieTap: taps.add, onAllTap: () => seeAllCalls++),
    overrides: [
      favorites.override,
      popularMoviesProvider.overrideWith((ref) => popular.future),
    ],
  );

  group('PopularMoviesSection', () {
    testWidgets('always shows the title and the "see all" button', (
      tester,
    ) async {
      await pumpSection(tester);

      expect(find.text('Что популярно'), findsOneWidget);
      expect(find.text('Посмотреть все'), findsOneWidget);
    });

    testWidgets('shows a skeleton while loading', (tester) async {
      await pumpSection(tester);

      expect(find.byType(ListSkeletonLoader), findsOneWidget);
      expect(find.byType(MovieCard), findsNothing);
    });

    testWidgets('shows a card for every movie', (tester) async {
      await pumpSection(tester);

      popular.complete([testMovie(1), testMovie(2), testMovie(3)]);
      await tester.pumpAsync();

      expect(find.byType(MovieCard), findsNWidgets(3));
      expect(find.text('Movie 1'), findsOneWidget);
      expect(find.byType(ListSkeletonLoader), findsNothing);
    });

    testWidgets('shows an empty state when nothing was found', (tester) async {
      await pumpSection(tester);

      popular.complete([]);
      await tester.pumpAsync();

      expect(find.byType(EmptyStateView), findsOneWidget);
      expect(find.text('Nothing found'), findsOneWidget);
    });

    testWidgets('shows the error message when loading fails', (tester) async {
      await pumpSection(tester);

      popular.fail(const FailureException(NetworkFailure()));
      await tester.pumpAsync();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('No internet connection'), findsOneWidget);
    });

    testWidgets('tapping a card calls onMovieTap with its id', (tester) async {
      await pumpSection(tester);
      popular.complete([testMovie(1), testMovie(2)]);
      await tester.pumpAsync();

      await tester.tap(find.text('Movie 2'));
      await tester.pump();

      expect(taps, [2]);
    });

    testWidgets('tapping see all calls onSeeAllTap', (tester) async {
      await pumpSection(tester);

      await tester.tap(find.text('Посмотреть все'));
      await tester.pump();

      expect(seeAllCalls, 1);
    });
  });
}
