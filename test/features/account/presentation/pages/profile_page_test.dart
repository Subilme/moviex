import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/widgets/error_view.dart';
import 'package:moviex/features/account/domain/entities/rated_movie.dart';
import 'package:moviex/features/account/presentation/pages/profile_page.dart';
import 'package:moviex/features/account/presentation/widgets/profile_header.dart';

import '../../../../helpers/fake_account_providers.dart';
import '../../../../helpers/fake_favorites_notifier.dart';
import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_async.dart';
import '../../../../helpers/stub_network_images.dart';

// Spinners and skeletons animate forever: use `pump()`, not `pumpAndSettle()`.

void main() {
  late AccountHarness account;
  late FavoritesHarness favorites;

  setUp(() {
    account = AccountHarness();
    favorites = FavoritesHarness();
  });

  Future<void> pumpPage(WidgetTester tester) => pumpApp(
    tester,
    const ProfilePage(),
    overrides: [favorites.override, ...account.overrides],
  );

  group('ProfilePage', () {
    testWidgetsWithStubbedImages(
      'has the "Profile" title and two action buttons',
      (tester) async {
        await pumpPage(tester);

        expect(find.widgetWithText(AppBar, 'Profile'), findsOneWidget);
        expect(find.byIcon(Icons.settings), findsOneWidget);
        expect(find.byIcon(Icons.logout), findsOneWidget);
      },
    );

    testWidgetsWithStubbedImages('shows a spinner while the user loads', (
      tester,
    ) async {
      await pumpPage(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(ProfileHeader), findsNothing);
    });

    testWidgetsWithStubbedImages(
      'shows the header, favorites and rated movies',
      (tester) async {
        await pumpPage(tester);

        account.completeUser(testUser());
        favorites.emit([testMovie(1), testMovie(2)]);
        account.completeRated([RatedMovie(movie: testMovie(3), rating: 9)]);
        await tester.pumpAsync();

        expect(find.byType(ProfileHeader), findsOneWidget);
        expect(find.text('alice'), findsOneWidget);
        expect(find.text('Избранное'), findsOneWidget);
        expect(find.text('Movie 1'), findsOneWidget);
        expect(find.text('Последние оценки'), findsOneWidget);
        expect(find.text('Movie 3'), findsOneWidget);
      },
    );

    testWidgetsWithStubbedImages(
      'a failed rated list does not break the page',
      (tester) async {
        await pumpPage(tester);

        account.completeUser(testUser());
        favorites.emit([]);
        account.failRated(const FailureException(NetworkFailure()));
        await tester.pumpAsync();

        expect(find.text('alice'), findsOneWidget);
        expect(find.byType(ErrorView), findsOneWidget);
      },
    );

    group('when the user fails to load', () {
      testWidgetsWithStubbedImages('shows the message and a Refresh button', (
        tester,
      ) async {
        await pumpPage(tester);

        account.failUser(const FailureException(UnauthorizedFailure()));
        await tester.pumpAsync();

        expect(find.text('Unauthorized'), findsOneWidget);
        expect(find.widgetWithText(ElevatedButton, 'Refresh'), findsOneWidget);
        expect(find.byType(ProfileHeader), findsNothing);
      });

      testWidgetsWithStubbedImages(
        'Refresh reloads both the user and the favorites',
        (tester) async {
          await pumpPage(tester);
          account.failUser(const FailureException(UnauthorizedFailure()));
          await tester.pumpAsync();

          await tester.tap(find.widgetWithText(ElevatedButton, 'Refresh'));
          await tester.pumpAsync();

          expect(account.userNotifier.refreshes, 1);
          expect(favorites.notifier.refreshes, 1);
        },
      );
    });
  });
}
