import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/app/application.dart';
import 'package:moviex/core/app/widgets/nav_bar.dart';
import 'package:moviex/core/theme/app_theme.dart';
import 'package:moviex/features/account/presentation/pages/favorite_page.dart';
import 'package:moviex/features/account/presentation/pages/profile_page.dart';
import 'package:moviex/features/movies/presentation/discover/pages/discover_page.dart';
import 'package:moviex/features/movies/presentation/discover/providers/popular_movies_notifier.dart';
import 'package:moviex/features/movies/presentation/discover/providers/trending_movies_provider.dart';
import 'package:moviex/features/movies/presentation/movie_detail/pages/movie_detail_page.dart';

import '../../../helpers/fake_account_providers.dart';
import '../../../helpers/fake_favorites_notifier.dart';
import '../../../helpers/fake_movie_detail_notifier.dart';
import '../../../helpers/fixtures.dart';
import '../../../helpers/screen_size.dart';
import '../../../helpers/stub_network_images.dart';

// These tests run the WHOLE app (the real `Application` and the real router).
// Only the data is fake, so each screen has something to show and never
// leaves a spinner running: `pumpAndSettle` would wait for it forever.

void main() {
  late FavoritesHarness favorites;
  late AccountHarness account;
  late MovieDetailHarness detail;
  late int popularBuilds;

  setUp(() {
    favorites = FavoritesHarness();
    account = AccountHarness();
    detail = MovieDetailHarness();
    popularBuilds = 0;
  });

  Future<void> pumpApplication(WidgetTester tester) async {
    // Tall, so that every card of the Discover tab is on screen.
    useScreen(tester, height: 1200);

    // Everything the three tabs and the details screen need.
    account.completeUser(testUser());
    account.completeRated([]);
    favorites.emit([testMovie(7)]);
    detail.complete(testMovie(3));

    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          favorites.override,
          detail.override,
          ...account.overrides,
          trendingMoviesProvider.overrideWith(
            (ref, filter) async => [testMovie(1), testMovie(2)],
          ),
          popularMoviesProvider.overrideWith((ref) async {
            popularBuilds++;
            return [testMovie(3), testMovie(4)];
          }),
        ],
        child: const Application(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder navLabel(String label) =>
      find.descendant(of: find.byType(NavBar), matching: find.text(label));

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(navLabel(label));
    await tester.pumpAndSettle();
  }

  group('tabs', () {
    testWidgetsWithStubbedImages('the app starts on the Discover tab', (
      tester,
    ) async {
      await pumpApplication(tester);

      expect(find.byType(DiscoverPage), findsOneWidget);
      expect(find.byType(ProfilePage), findsNothing);
      expect(navLabel('Discover'), findsOneWidget);
      expect(navLabel('Profile'), findsOneWidget);
    });

    testWidgetsWithStubbedImages('the Profile tab opens the profile', (
      tester,
    ) async {
      await pumpApplication(tester);

      await openTab(tester, 'Profile');

      expect(find.byType(ProfilePage), findsOneWidget);
      expect(find.byType(DiscoverPage), findsNothing);
    });

    testWidgetsWithStubbedImages('the Discover tab brings the list back', (
      tester,
    ) async {
      await pumpApplication(tester);
      await openTab(tester, 'Profile');

      await openTab(tester, 'Discover');

      expect(find.byType(DiscoverPage), findsOneWidget);
      expect(find.byType(ProfilePage), findsNothing);
    });

    testWidgetsWithStubbedImages('the selected tab is highlighted', (
      tester,
    ) async {
      await pumpApplication(tester);
      Color? colorOf(String label) =>
          tester.widget<Text>(navLabel(label)).style?.color;

      expect(colorOf('Discover'), AppColors.primary);
      expect(colorOf('Profile'), isNot(AppColors.primary));

      await openTab(tester, 'Profile');

      expect(colorOf('Profile'), AppColors.primary);
      expect(colorOf('Discover'), isNot(AppColors.primary));
    });

    testWidgetsWithStubbedImages(
      'a tab keeps its state while another one is open',
      (tester) async {
        await pumpApplication(tester);
        expect(popularBuilds, 1);

        await openTab(tester, 'Profile');
        await openTab(tester, 'Discover');

        // Discover was not rebuilt from scratch: the list was not loaded again.
        expect(popularBuilds, 1);
      },
    );
  });

  group('movie details', () {
    testWidgetsWithStubbedImages(
      'tapping a card opens the details of that movie',
      (tester) async {
        await pumpApplication(tester);

        await tester.tap(find.text('Movie 3'));
        await tester.pumpAndSettle();

        expect(find.byType(MovieDetailPage), findsOneWidget);
        expect(detail.notifier?.movieId, 3);
      },
    );

    testWidgetsWithStubbedImages('the details screen has no tab bar', (
      tester,
    ) async {
      await pumpApplication(tester);

      await tester.tap(find.text('Movie 3'));
      await tester.pumpAndSettle();

      expect(find.byType(NavBar), findsNothing);
    });

    testWidgetsWithStubbedImages('the back button returns to the list', (
      tester,
    ) async {
      await pumpApplication(tester);
      await tester.tap(find.text('Movie 3'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.byType(MovieDetailPage), findsNothing);
      expect(find.byType(DiscoverPage), findsOneWidget);
      expect(find.byType(NavBar), findsOneWidget);
    });

    testWidgetsWithStubbedImages('a trending card opens details too', (
      tester,
    ) async {
      await pumpApplication(tester);

      await tester.tap(find.text('Movie 1'));
      await tester.pumpAndSettle();

      expect(detail.notifier?.movieId, 1);
    });
  });

  group('favorites', () {
    testWidgetsWithStubbedImages(
      '"see all" on the profile opens the favorites page',
      (tester) async {
        await pumpApplication(tester);
        await openTab(tester, 'Profile');

        await tester.tap(find.text('Посмотреть все'));
        await tester.pumpAndSettle();

        expect(find.byType(FavoritePage), findsOneWidget);
        expect(find.byType(NavBar), findsNothing);
      },
    );

    testWidgetsWithStubbedImages(
      'going back from the favorites returns to the profile',
      (tester) async {
        await pumpApplication(tester);
        await openTab(tester, 'Profile');
        await tester.tap(find.text('Посмотреть все'));
        await tester.pumpAndSettle();

        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.byType(FavoritePage), findsNothing);
        expect(find.byType(ProfilePage), findsOneWidget);
      },
    );
  });
}
