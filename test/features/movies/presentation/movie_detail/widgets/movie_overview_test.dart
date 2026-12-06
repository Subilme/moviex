import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/features/movies/domain/entities/genre.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/presentation/movie_detail/widgets/movie_overview.dart';

import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';
import '../../../../../helpers/stub_network_images.dart';

Movie movie({
  String? releaseDate,
  double voteAverage = 7.456,
  int voteCount = 1200,
  List<Genre> genres = const [],
  String? posterPath,
}) => testMovie(1).copyWith(
  title: 'Fight Club',
  originalTitle: 'Original Title',
  releaseDate: releaseDate,
  voteAverage: voteAverage,
  voteCount: voteCount,
  genres: genres,
  posterPath: posterPath,
);

Future<void> pumpOverview(WidgetTester tester, Movie movie) =>
    pumpApp(tester, MovieOverview(movie: movie));

void main() {
  group('MovieOverview', () {
    testWidgetsWithStubbedImages('shows the title', (tester) async {
      await pumpOverview(tester, movie());

      expect(find.text('Fight Club'), findsOneWidget);
    });

    group('year and original title', () {
      testWidgetsWithStubbedImages('are shown together', (tester) async {
        await pumpOverview(tester, movie(releaseDate: '2024-05-10'));

        expect(find.text('2024 · Original Title'), findsOneWidget);
      });

      testWidgetsWithStubbedImages('only the original title without a date', (
        tester,
      ) async {
        await pumpOverview(tester, movie());

        expect(find.text('Original Title'), findsOneWidget);
      });

      testWidgetsWithStubbedImages('an empty date is treated as no date', (
        tester,
      ) async {
        await pumpOverview(tester, movie(releaseDate: ''));

        expect(find.text('Original Title'), findsOneWidget);
      });

      testWidgetsWithStubbedImages('an invalid date is treated as no date', (
        tester,
      ) async {
        await pumpOverview(tester, movie(releaseDate: 'not a date'));

        expect(find.text('Original Title'), findsOneWidget);
      });
    });

    group('rating', () {
      testWidgetsWithStubbedImages(
        'shows the average with one decimal and the votes',
        (tester) async {
          await pumpOverview(tester, movie());

          expect(find.text('7.5'), findsOneWidget);
          expect(find.text('(1200 votes)'), findsOneWidget);
          expect(find.byIcon(Icons.star), findsOneWidget);
        },
      );

      testWidgetsWithStubbedImages('hides the votes when there are none', (
        tester,
      ) async {
        await pumpOverview(tester, movie(voteCount: 0));

        expect(find.textContaining('votes'), findsNothing);
      });
    });

    group('genres', () {
      testWidgetsWithStubbedImages('are joined in one line', (tester) async {
        await pumpOverview(
          tester,
          movie(
            genres: const [
              Genre(id: 18, name: 'Drama'),
              Genre(id: 53, name: 'Thriller'),
            ],
          ),
        );

        expect(find.text('Drama · Thriller'), findsOneWidget);
      });

      testWidgetsWithStubbedImages('no genres, no line', (tester) async {
        // Without a release date and genres there is no "·" anywhere.
        await pumpOverview(tester, movie());

        expect(find.textContaining('·'), findsNothing);
      });
    });

    group('poster', () {
      testWidgetsWithStubbedImages('without a path there is no network image', (
        tester,
      ) async {
        await pumpOverview(tester, movie());

        expect(find.byType(Image), findsNothing);
      });

      testWidgetsWithStubbedImages('with a path it loads the TMDB w500 image', (
        tester,
      ) async {
        await pumpOverview(tester, movie(posterPath: '/poster.jpg'));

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
    });

    testWidgetsWithStubbedImages('a very long title does not overflow', (
      tester,
    ) async {
      await pumpOverview(
        tester,
        movie().copyWith(title: 'A very long title ' * 20),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
