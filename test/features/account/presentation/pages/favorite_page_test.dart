import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/widgets/empty_state_view.dart';
import 'package:moviex/core/widgets/movie_card.dart';
import 'package:moviex/features/account/presentation/pages/favorite_page.dart';
import 'package:moviex/features/account/presentation/providers/favorites_sync_status_provider.dart';

import '../../../../helpers/fake_favorites_notifier.dart';
import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';

// Spinners and progress bars animate forever: use `pump()`, not
// `pumpAndSettle()`.

void main() {
  late FavoritesHarness favorites;

  setUp(() => favorites = FavoritesHarness());

  Future<void> pumpPage(WidgetTester tester) =>
      pumpApp(tester, const FavoritePage(), overrides: [favorites.override]);

  void setStatus(WidgetTester tester, FavoritesSyncStatus status) {
    ProviderScope.containerOf(tester.element(find.byType(FavoritePage)))
        .read(favoritesSyncStatusProvider.notifier)
        .setStatus(status);
  }

  group('FavoritePage', () {
    testWidgets('has the "Favorites" title', (tester) async {
      await pumpPage(tester);

      expect(find.widgetWithText(AppBar, 'Favorites'), findsOneWidget);
    });

    testWidgets('shows a spinner while the favorites load', (tester) async {
      await pumpPage(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(EmptyStateView), findsNothing);
    });

    group('with no favorites', () {
      testWidgets('shows the empty state', (tester) async {
        await pumpPage(tester);

        favorites.emit([]);
        await tester.pump();

        expect(find.text('No favorites yet'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      });

      testWidgets('the Refresh button asks for a refresh', (tester) async {
        await pumpPage(tester);
        favorites.emit([]);
        await tester.pump();

        await tester.tap(find.widgetWithText(ElevatedButton, 'Refresh'));
        await tester.pump();

        expect(favorites.notifier.refreshes, 1);
      });

      testWidgets('shows a spinner instead while a sync is running', (
        tester,
      ) async {
        await pumpPage(tester);
        favorites.emit([]);
        setStatus(tester, FavoritesSyncStatus.syncing);
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('No favorites yet'), findsNothing);
      });

      testWidgets('shows the empty state again when the sync ends', (
        tester,
      ) async {
        await pumpPage(tester);
        favorites.emit([]);
        setStatus(tester, FavoritesSyncStatus.syncing);
        await tester.pump();

        setStatus(tester, FavoritesSyncStatus.idle);
        await tester.pump();

        expect(find.text('No favorites yet'), findsOneWidget);
      });
    });

    testWidgets('shows a card for every favorite', (tester) async {
      await pumpPage(tester);

      favorites.emit([testMovie(1), testMovie(2)]);
      await tester.pump();

      expect(find.byType(MovieCard), findsNWidgets(2));
      expect(find.text('Movie 1'), findsOneWidget);
      expect(find.text('Movie 2'), findsOneWidget);
      expect(find.byType(EmptyStateView), findsNothing);
    });

    testWidgets('shows the sync banner above the content', (tester) async {
      await pumpPage(tester);
      favorites.emit([testMovie(1)]);
      setStatus(tester, FavoritesSyncStatus.offline);
      await tester.pump();

      expect(find.textContaining('offline'), findsOneWidget);
      expect(find.byType(MovieCard), findsOneWidget);
    });

    group('when loading fails', () {
      testWidgets('shows the message and a Refresh button', (tester) async {
        await pumpPage(tester);

        favorites.emitError(const FailureException(NetworkFailure()));
        await tester.pump();

        expect(find.text('No internet connection'), findsOneWidget);
        expect(find.widgetWithText(ElevatedButton, 'Refresh'), findsOneWidget);
      });

      testWidgets('the Refresh button asks for a refresh', (tester) async {
        await pumpPage(tester);
        favorites.emitError(const FailureException(ServerFailure()));
        await tester.pump();

        await tester.tap(find.widgetWithText(ElevatedButton, 'Refresh'));
        await tester.pump();

        expect(favorites.notifier.refreshes, 1);
      });
    });
  });
}
