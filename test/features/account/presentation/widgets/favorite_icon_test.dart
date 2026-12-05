import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/theme/app_theme.dart';
import 'package:moviex/features/account/presentation/widgets/favorite_icon.dart';

import '../../../../helpers/fake_favorites_notifier.dart';
import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_async.dart';

void main() {
  late FavoritesHarness favorites;

  setUp(() => favorites = FavoritesHarness());

  Future<void> pumpIcon(WidgetTester tester, int movieId) => pumpApp(
    tester,
    FavoriteIcon(movie: testMovie(movieId)),
    overrides: [favorites.override],
  );

  group('FavoriteIcon', () {
    testWidgets('is an empty heart while the favorites are loading', (
      tester,
    ) async {
      await pumpIcon(tester, 1);

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsNothing);
    });

    testWidgets('is an empty heart for a movie that is not a favorite', (
      tester,
    ) async {
      await pumpIcon(tester, 1);

      favorites.emit([testMovie(2)]); // another movie is a favorite
      await tester.pumpAsync();

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsNothing);
    });

    testWidgets('is a filled heart in the primary color for a favorite', (
      tester,
    ) async {
      await pumpIcon(tester, 1);

      favorites.emit([testMovie(1)]);
      await tester.pumpAsync();

      expect(find.byIcon(Icons.favorite_border), findsNothing);
      final icon = tester.widget<Icon>(find.byIcon(Icons.favorite));
      expect(icon.color, AppColors.primary);
    });

    testWidgets('follows the favorites as they change', (tester) async {
      await pumpIcon(tester, 1);

      favorites.emit([testMovie(1)]);
      await tester.pumpAsync();
      expect(find.byIcon(Icons.favorite), findsOneWidget);

      favorites.emit([]);
      await tester.pumpAsync();
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('tapping asks to toggle exactly this movie', (tester) async {
      await pumpIcon(tester, 7);
      favorites.emit([]);
      await tester.pumpAsync();

      await tester.tap(find.byType(IconButton));
      await tester.pumpAsync();

      expect(favorites.notifier.toggled.map((m) => m.id), [7]);
    });
  });
}
