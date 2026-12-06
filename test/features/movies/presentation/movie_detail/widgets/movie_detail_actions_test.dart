import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/domain/entities/movie_video.dart';
import 'package:moviex/features/movies/presentation/movie_detail/widgets/movie_detail_actions.dart';

import '../../../../../helpers/fake_favorites_notifier.dart';
import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';
import '../../../../../helpers/pump_async.dart';

MovieVideo video({
  VideoSite site = VideoSite.youtube,
  VideoType type = VideoType.trailer,
}) => MovieVideo(
  name: 'Trailer',
  key: 'abc123',
  site: site,
  size: 1080,
  type: type,
  official: true,
  publishedAt: DateTime.utc(2024),
  id: 'v1',
);

void main() {
  late FavoritesHarness favorites;

  setUp(() => favorites = FavoritesHarness());

  Future<void> pumpActions(WidgetTester tester, Movie movie) => pumpApp(
    tester,
    MovieDetailActions(movie: movie),
    overrides: [favorites.override],
  );

  // Opening the trailer calls the url_launcher plugin, which does not exist
  // in tests, so only its presence is checked.
  group('trailer button', () {
    testWidgets('is shown for a movie with a YouTube trailer', (tester) async {
      await pumpActions(tester, testMovie(1).copyWith(videos: [video()]));

      expect(find.text('Watch trailer'), findsOneWidget);
      expect(find.byIcon(Icons.play_circle), findsOneWidget);
    });

    testWidgets('is hidden when the movie has no videos', (tester) async {
      await pumpActions(tester, testMovie(1));

      expect(find.text('Watch trailer'), findsNothing);
    });

    testWidgets('is hidden when the only trailer is not on YouTube', (
      tester,
    ) async {
      await pumpActions(
        tester,
        testMovie(1).copyWith(videos: [video(site: VideoSite.unknown)]),
      );

      expect(find.text('Watch trailer'), findsNothing);
    });

    testWidgets('is hidden when the only video is a teaser', (tester) async {
      await pumpActions(
        tester,
        testMovie(1).copyWith(videos: [video(type: VideoType.teaser)]),
      );

      expect(find.text('Watch trailer'), findsNothing);
    });
  });

  group('favorite button', () {
    testWidgets('is always shown', (tester) async {
      await pumpActions(tester, testMovie(1));

      expect(find.text('Favorite'), findsOneWidget);
    });

    testWidgets('shows an empty heart for a movie that is not a favorite', (
      tester,
    ) async {
      await pumpActions(tester, testMovie(1));
      favorites.emit([]);
      await tester.pumpAsync();

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsNothing);
    });

    testWidgets('shows a white filled heart for a favorite', (tester) async {
      await pumpActions(tester, testMovie(1));
      favorites.emit([testMovie(1)]);
      await tester.pumpAsync();

      expect(find.byIcon(Icons.favorite_border), findsNothing);
      final icon = tester.widget<Icon>(find.byIcon(Icons.favorite));
      expect(icon.color, Colors.white);
    });

    testWidgets('tapping asks to toggle this movie', (tester) async {
      await pumpActions(tester, testMovie(7));
      favorites.emit([]);
      await tester.pumpAsync();

      await tester.tap(find.text('Favorite'));
      await tester.pump();

      expect(favorites.notifier.toggled.map((m) => m.id), [7]);
    });
  });

  testWidgets('both buttons share the row when there is a trailer', (
    tester,
  ) async {
    await pumpActions(tester, testMovie(1).copyWith(videos: [video()]));

    final trailer = tester.getSize(
      find.widgetWithText(ElevatedButton, 'Watch trailer'),
    );
    final favorite = tester.getSize(
      find.widgetWithText(ElevatedButton, 'Favorite'),
    );
    expect(trailer.width, favorite.width);
  });
}
