import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/features/account/presentation/providers/favorites_sync_status_provider.dart';
import 'package:moviex/features/account/presentation/widgets/favorites_sync_banner.dart';

import '../../../../helpers/pump_app.dart';

// The progress bar animates forever: use `pump()`, never `pumpAndSettle()`.

/// The container behind the widget: lets a test change the sync status the
/// way the favorites notifier does.
void setStatus(WidgetTester tester, FavoritesSyncStatus status) {
  ProviderScope.containerOf(tester.element(find.byType(FavoritesSyncBanner)))
      .read(favoritesSyncStatusProvider.notifier)
      .setStatus(status);
}

void main() {
  group('FavoritesSyncBanner', () {
    testWidgets('shows nothing while everything is in sync', (tester) async {
      await pumpApp(tester, const FavoritesSyncBanner());

      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.byType(Icon), findsNothing);
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('shows a thin progress bar while syncing', (tester) async {
      await pumpApp(tester, const FavoritesSyncBanner());

      setStatus(tester, FavoritesSyncStatus.syncing);
      await tester.pump();

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('tells the user they are offline', (tester) async {
      await pumpApp(tester, const FavoritesSyncBanner());

      setStatus(tester, FavoritesSyncStatus.offline);
      await tester.pump();

      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(find.textContaining('offline'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('tells the user the sync failed', (tester) async {
      await pumpApp(tester, const FavoritesSyncBanner());

      setStatus(tester, FavoritesSyncStatus.failed);
      await tester.pump();

      expect(find.byIcon(Icons.sync_problem), findsOneWidget);
      expect(find.textContaining('sync with TMDB'), findsOneWidget);
    });

    testWidgets('follows the status as it changes', (tester) async {
      await pumpApp(tester, const FavoritesSyncBanner());

      setStatus(tester, FavoritesSyncStatus.offline);
      await tester.pump();
      expect(find.byIcon(Icons.cloud_off), findsOneWidget);

      setStatus(tester, FavoritesSyncStatus.syncing);
      await tester.pump();
      expect(find.byIcon(Icons.cloud_off), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      setStatus(tester, FavoritesSyncStatus.idle);
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('the message banner spans the whole width', (tester) async {
      await pumpApp(tester, const FavoritesSyncBanner());

      setStatus(tester, FavoritesSyncStatus.offline);
      await tester.pump();

      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(
        tester.getSize(find.byType(FavoritesSyncBanner)).width,
        screen.width,
      );
    });
  });
}
