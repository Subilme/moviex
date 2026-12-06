import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/widgets/empty_state_view.dart';
import 'package:moviex/core/widgets/error_view.dart';
import 'package:moviex/core/widgets/movie_card.dart';
import 'package:moviex/core/widgets/skeleton_loader/list_skeleton_loader.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/domain/entities/trending_filter.dart';
import 'package:moviex/features/movies/presentation/discover/providers/trending_movies_provider.dart';
import 'package:moviex/features/movies/presentation/discover/widgets/trending_movies_section.dart';

import '../../../../../helpers/fake_favorites_notifier.dart';
import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';

void main() {
  late FavoritesHarness favorites;
  late List<TrendingFilter> requested;
  late Future<List<Movie>> Function(TrendingFilter filter) source;
  late List<int> taps;

  setUp(() {
    favorites = FavoritesHarness();
    requested = [];
    taps = [];
    // By default "today" has movie 1 and "this week" has movie 2.
    source = (filter) async => [
      testMovie(filter == TrendingFilter.day ? 1 : 2),
    ];
  });

  Future<void> pumpSection(WidgetTester tester) => pumpApp(
    tester,
    TrendingMoviesSection(onMovieTap: taps.add),
    overrides: [
      favorites.override,
      trendingMoviesProvider.overrideWith((ref, filter) {
        requested.add(filter);
        return source(filter);
      }),
    ],
  );

  group('TrendingMoviesSection', () {
    testWidgets('shows the title and a tab for every filter', (tester) async {
      await pumpSection(tester);
      await tester.pumpAndSettle();

      expect(find.text('В тренде'), findsOneWidget);
      expect(find.text('Сегодня'), findsOneWidget);
      expect(find.text('На этой неделе'), findsOneWidget);
    });

    testWidgets('starts with "today" and loads only that filter', (
      tester,
    ) async {
      await pumpSection(tester);
      await tester.pumpAndSettle();

      expect(requested, [TrendingFilter.day]);
      expect(find.text('Movie 1'), findsOneWidget);
      expect(find.text('Movie 2'), findsNothing);
    });

    testWidgets('a tab switches the list to the other filter', (tester) async {
      await pumpSection(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('На этой неделе'));
      await tester.pumpAndSettle();

      expect(requested, contains(TrendingFilter.week));
      expect(find.text('Movie 2'), findsOneWidget);
      expect(find.text('Movie 1'), findsNothing);
    });

    testWidgets('switching back shows the first list again', (tester) async {
      await pumpSection(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('На этой неделе'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Сегодня'));
      await tester.pumpAndSettle();

      expect(find.text('Movie 1'), findsOneWidget);
      expect(find.text('Movie 2'), findsNothing);
    });

    testWidgets('tapping the selected tab does not load anything again', (
      tester,
    ) async {
      await pumpSection(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Сегодня'));
      await tester.pumpAndSettle();

      expect(requested, [TrendingFilter.day]);
    });

    testWidgets('shows a skeleton while loading', (tester) async {
      // The answer never arrives. The skeleton animates forever: use pump().
      source = (filter) => Completer<List<Movie>>().future;

      await pumpSection(tester);
      await tester.pump();

      expect(find.byType(ListSkeletonLoader), findsOneWidget);
      expect(find.byType(MovieCard), findsNothing);
    });

    testWidgets('shows an empty state when nothing was found', (tester) async {
      source = (filter) async => <Movie>[];

      await pumpSection(tester);
      await tester.pumpAndSettle();

      expect(find.byType(EmptyStateView), findsOneWidget);
      expect(find.text('Nothing found'), findsOneWidget);
    });

    testWidgets('shows the error message when loading fails', (tester) async {
      source = (filter) async => throw const FailureException(ServerFailure());

      await pumpSection(tester);
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Server error'), findsOneWidget);
    });

    testWidgets('tapping a card calls onMovieTap with its id', (tester) async {
      await pumpSection(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Movie 1'));
      await tester.pump();

      expect(taps, [1]);
    });

    testWidgets('the tabs follow the order of TrendingFilter', (tester) async {
      await pumpSection(tester);
      await tester.pumpAndSettle();

      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.tabs, hasLength(TrendingFilter.values.length));
      expect(tabBar.controller!.index, TrendingFilter.day.index);
    });
  });
}
