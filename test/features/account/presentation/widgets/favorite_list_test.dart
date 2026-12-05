import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/widgets/error_view.dart';
import 'package:moviex/core/widgets/movie_card.dart';
import 'package:moviex/core/widgets/skeleton_loader/list_skeleton_loader.dart';
import 'package:moviex/features/account/presentation/widgets/favorite_list.dart';

import '../../../../helpers/fake_favorites_notifier.dart';
import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';

// While loading, the skeleton animates forever: use `pump()`, not
// `pumpAndSettle()`.

void main() {
  late FavoritesHarness favorites;
  late int allTaps;
  late List<int> movieTaps;

  setUp(() {
    favorites = FavoritesHarness();
    allTaps = 0;
    movieTaps = [];
  });

  Future<void> pumpList(WidgetTester tester) => pumpApp(
    tester,
    FavoriteList(onAllTap: () => allTaps++, onMovieTap: movieTaps.add),
    overrides: [favorites.override],
  );

  group('FavoriteList', () {
    testWidgets('shows a skeleton while the favorites load', (tester) async {
      await pumpList(tester);

      expect(find.byType(ListSkeletonLoader), findsOneWidget);
      expect(find.byType(MovieCard), findsNothing);
    });

    testWidgets('shows the error message when loading fails', (tester) async {
      await pumpList(tester);

      favorites.emitError(const FailureException(NetworkFailure()));
      await tester.pump();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('No internet connection'), findsOneWidget);
    });

    testWidgets('shows nothing at all when there are no favorites', (
      tester,
    ) async {
      await pumpList(tester);

      favorites.emit([]);
      await tester.pump();

      expect(find.text('Избранное'), findsNothing);
      expect(find.byType(MovieCard), findsNothing);
      expect(find.byType(ListSkeletonLoader), findsNothing);
    });

    testWidgets('shows the title and a card for every favorite', (
      tester,
    ) async {
      await pumpList(tester);

      favorites.emit([testMovie(1), testMovie(2), testMovie(3)]);
      await tester.pump();

      expect(find.text('Избранное'), findsOneWidget);
      expect(find.byType(MovieCard), findsNWidgets(3));
      expect(find.text('Movie 1'), findsOneWidget);
      expect(find.text('Movie 3'), findsOneWidget);
    });

    testWidgets('"Посмотреть все" calls onAllTap', (tester) async {
      await pumpList(tester);
      favorites.emit([testMovie(1)]);
      await tester.pump();

      await tester.tap(find.text('Посмотреть все'));
      await tester.pump();

      expect(allTaps, 1);
    });

    testWidgets('tapping a card calls onMovieTap with its id', (tester) async {
      await pumpList(tester);
      favorites.emit([testMovie(1), testMovie(2)]);
      await tester.pump();

      await tester.tap(find.text('Movie 2'));
      await tester.pump();

      expect(movieTaps, [2]);
    });

    testWidgets('the list updates when a favorite is removed', (tester) async {
      await pumpList(tester);
      favorites.emit([testMovie(1), testMovie(2)]);
      await tester.pump();

      favorites.emit([testMovie(2)]);
      await tester.pump();

      expect(find.text('Movie 1'), findsNothing);
      expect(find.text('Movie 2'), findsOneWidget);
    });
  });
}
