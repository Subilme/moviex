import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/features/account/domain/entities/user.dart';
import 'package:moviex/features/account/presentation/widgets/profile_header.dart';

import '../../../../helpers/fake_account_providers.dart';
import '../../../../helpers/fake_favorites_notifier.dart';
import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/stub_network_images.dart';

/// "en" -> the flag letters E and N (regional indicator symbols).
final enFlag = String.fromCharCodes([0x1F1EA, 0x1F1F3]);

void main() {
  late FavoritesHarness favorites;

  setUp(() => favorites = FavoritesHarness());

  Future<void> pumpHeader(WidgetTester tester, User user) => pumpApp(
    tester,
    ProfileHeader(user: user),
    overrides: [favorites.override],
  );

  group('ProfileHeader', () {
    testWidgetsWithStubbedImages('shows the username', (tester) async {
      await pumpHeader(tester, testUser());

      expect(find.text('alice'), findsOneWidget);
    });

    testWidgetsWithStubbedImages(
      'shows the name with the language and country',
      (tester) async {
        await pumpHeader(tester, testUser(language: 'en', country: 'ru'));

        expect(find.text('Alice'), findsOneWidget);
        expect(find.text('$enFlag EN · RU'), findsOneWidget);
      },
    );

    testWidgetsWithStubbedImages(
      'shows only the language when there is no country',
      (tester) async {
        await pumpHeader(tester, testUser(language: 'en'));

        expect(find.text('$enFlag EN'), findsOneWidget);
        expect(find.textContaining('·'), findsNothing);
      },
    );

    testWidgetsWithStubbedImages(
      'shows only the country when there is no language',
      (tester) async {
        await pumpHeader(tester, testUser(country: 'ru'));

        expect(find.text('RU'), findsOneWidget);
        expect(find.textContaining('·'), findsNothing);
      },
    );

    testWidgetsWithStubbedImages(
      'country and language are shown only next to a name',
      (tester) async {
        // Current behavior: they live in the same row as the name.
        await pumpHeader(
          tester,
          testUser(name: null, language: 'en', country: 'ru'),
        );

        expect(find.text('alice'), findsOneWidget);
        expect(find.textContaining('RU'), findsNothing);
      },
    );

    testWidgetsWithStubbedImages('an empty name is treated as no name', (
      tester,
    ) async {
      await pumpHeader(tester, testUser(name: '', country: 'ru'));

      expect(find.text('RU'), findsNothing);
    });

    testWidgetsWithStubbedImages('shows the description when there is one', (
      tester,
    ) async {
      await pumpHeader(tester, testUser(description: 'Loves cinema'));

      expect(find.text('Loves cinema'), findsOneWidget);
    });

    testWidgetsWithStubbedImages('loads the avatar from the user avatarUrl', (
      tester,
    ) async {
      await pumpHeader(
        tester,
        testUser(avatarUrl: 'https://example.com/avatar.jpg'),
      );

      final image = tester.widget<Image>(find.byType(Image));
      expect(
        image.image,
        isA<NetworkImage>().having(
          (i) => i.url,
          'url',
          'https://example.com/avatar.jpg',
        ),
      );
    });

    testWidgetsWithStubbedImages('shows the number of favorites', (
      tester,
    ) async {
      await pumpHeader(tester, testUser());
      expect(find.text('0'), findsOneWidget); // still loading: zero

      favorites.emit([testMovie(1), testMovie(2), testMovie(3)]);
      await tester.pump();

      expect(find.text('3'), findsOneWidget);
      expect(find.text('0'), findsNothing);
    });
  });
}
