import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/widgets/movie_card.dart';
import 'package:moviex/features/movies/presentation/discover/pages/discover_page.dart';
import 'package:moviex/features/movies/presentation/discover/providers/popular_movies_notifier.dart';
import 'package:moviex/features/movies/presentation/discover/providers/trending_movies_provider.dart';
import 'package:moviex/features/movies/presentation/discover/widgets/popular_movies_section.dart';
import 'package:moviex/features/movies/presentation/discover/widgets/trending_movies_section.dart';

import '../../../../../helpers/fake_favorites_notifier.dart';
import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';
import '../../../../../helpers/screen_size.dart';

void main() {
  late FavoritesHarness favorites;

  setUp(() => favorites = FavoritesHarness());

  Future<void> pumpPage(WidgetTester tester) {
    // Tall, so that both sections are on screen without scrolling.
    useScreen(tester, height: 1200);
    return pumpApp(
      tester,
      const DiscoverPage(),
      overrides: [
        favorites.override,
        trendingMoviesProvider.overrideWith(
          (ref, filter) async => [testMovie(1), testMovie(2)],
        ),
        popularMoviesProvider.overrideWith(
          (ref) async => [testMovie(3), testMovie(4)],
        ),
      ],
    );
  }

  group('DiscoverPage', () {
    testWidgets('has the "Discover" title', (tester) async {
      await pumpPage(tester);
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Discover'), findsOneWidget);
    });

    testWidgets('shows the trending and the popular sections', (tester) async {
      await pumpPage(tester);
      await tester.pumpAndSettle();

      expect(find.byType(TrendingMoviesSection), findsOneWidget);
      expect(find.byType(PopularMoviesSection), findsOneWidget);
      expect(find.text('В тренде'), findsOneWidget);
      expect(find.text('Что популярно'), findsOneWidget);
    });

    testWidgets('each section shows its own movies', (tester) async {
      await pumpPage(tester);
      await tester.pumpAndSettle();

      expect(find.byType(MovieCard), findsNWidgets(4));
      expect(find.text('Movie 1'), findsOneWidget); // trending
      expect(find.text('Movie 3'), findsOneWidget); // popular
    });

    testWidgets('the trending section sits above the popular one', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.pumpAndSettle();

      final trendingTop = tester.getTopLeft(find.text('В тренде')).dy;
      final popularTop = tester.getTopLeft(find.text('Что популярно')).dy;
      expect(trendingTop, lessThan(popularTop));
    });
  });
}
