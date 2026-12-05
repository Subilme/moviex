import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/widgets/movie_card.dart';
import 'package:moviex/features/account/presentation/providers/favorites_notifier.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/pump_app.dart';

/// MovieCard contains a FavoriteIcon, which reads the favorites. Here we only
/// decide what it reads: the favorites themselves are tested elsewhere.
Future<void> pumpCard(
  WidgetTester tester,
  Movie movie, {
  VoidCallback? onTap,
  bool isFavorite = false,
}) {
  return pumpApp(
    tester,
    MovieCard(movie: movie, onTap: onTap),
    overrides: [isFavoriteProvider(movie.id).overrideWithValue(isFavorite)],
  );
}

void main() {
  group('MovieCard', () {
    testWidgets('shows the title and the rating with one decimal', (
      tester,
    ) async {
      final movie = testMovie(1)
          .copyWith(title: 'Fight Club', voteAverage: 7.456);

      await pumpCard(tester, movie);

      expect(find.text('Fight Club'), findsOneWidget);
      expect(find.text('7.5'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('a whole rating still shows one decimal', (tester) async {
      await pumpCard(tester, testMovie(1).copyWith(voteAverage: 8));

      expect(find.text('8.0'), findsOneWidget);
    });

    testWidgets('without a poster there is no image', (tester) async {
      await pumpCard(tester, testMovie(1));

      expect(find.byType(Image), findsNothing);
    });

    testWidgets('with a poster it loads the TMDB w500 image', (tester) async {
      await pumpCard(tester, testMovie(1).copyWith(posterPath: '/poster.jpg'));

      final image = tester.widget<Image>(find.byType(Image));
      expect(
        image.image,
        isA<NetworkImage>().having(
          (i) => i.url,
          'url',
          'https://image.tmdb.org/t/p/w500/poster.jpg',
        ),
      );
    });

    testWidgets('calls onTap when the card is tapped', (tester) async {
      var taps = 0;
      await pumpCard(tester, testMovie(1), onTap: () => taps++);

      await tester.tap(find.text('Movie 1'));
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('shows an empty heart for a movie that is not a favorite', (
      tester,
    ) async {
      await pumpCard(tester, testMovie(1), isFavorite: false);

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsNothing);
    });

    testWidgets('shows a filled heart for a favorite movie', (tester) async {
      await pumpCard(tester, testMovie(1), isFavorite: true);

      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsNothing);
    });

    testWidgets('is 140 wide by default and follows a custom width', (
      tester,
    ) async {
      await pumpCard(tester, testMovie(1));
      expect(tester.getSize(find.byType(MovieCard)).width, 140);

      await pumpApp(
        tester,
        MovieCard(movie: testMovie(1), width: 200),
        overrides: [isFavoriteProvider(1).overrideWithValue(false)],
      );
      expect(tester.getSize(find.byType(MovieCard)).width, 200);
    });

    testWidgets('a very long title does not overflow', (tester) async {
      await pumpCard(tester, testMovie(1).copyWith(title: 'A' * 200));

      expect(tester.takeException(), isNull);
    });
  });
}
