import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/presentation/movie_detail/widgets/movie_info_section.dart';

import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';

Movie fullMovie() => testMovie(1).copyWith(
  overview: 'A man starts a club.',
  releaseDate: '2024-01-05',
  budget: 63000000,
  revenue: 250000000,
  runtime: 139,
);

Future<void> pumpInfo(WidgetTester tester, Movie movie) =>
    pumpApp(tester, MovieInfoSection(movie: movie));

void main() {
  group('MovieInfoSection', () {
    testWidgets('shows the overview text under its title', (tester) async {
      await pumpInfo(tester, fullMovie());

      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('A man starts a club.'), findsOneWidget);
    });

    testWidgets('has no overview block without an overview', (tester) async {
      await pumpInfo(tester, fullMovie().copyWith(overview: null));

      expect(find.text('Overview'), findsNothing);
    });

    testWidgets('an empty overview is treated as none', (tester) async {
      await pumpInfo(tester, fullMovie().copyWith(overview: ''));

      expect(find.text('Overview'), findsNothing);
    });

    testWidgets('always shows the "Movie details" block', (tester) async {
      await pumpInfo(tester, testMovie(1));

      expect(find.text('Movie details'), findsOneWidget);
      expect(find.text('Release date'), findsOneWidget);
      expect(find.text('Budget'), findsOneWidget);
      expect(find.text('Runtime'), findsOneWidget);
      expect(find.text('Revenue'), findsOneWidget);
    });

    testWidgets('formats the date, the money and the runtime', (tester) async {
      await pumpInfo(tester, fullMovie());

      expect(find.text('January 05, 2024'), findsOneWidget);
      expect(find.text(r'$63M'), findsOneWidget);
      expect(find.text(r'$250M'), findsOneWidget);
      expect(find.text('139 minutes'), findsOneWidget);
    });

    testWidgets('missing values are shown as a dash', (tester) async {
      // No date, no budget, no runtime, no revenue.
      await pumpInfo(tester, testMovie(1));

      expect(find.text('—'), findsNWidgets(4));
    });

    testWidgets('an invalid date is shown as a dash', (tester) async {
      await pumpInfo(tester, fullMovie().copyWith(releaseDate: 'not a date'));

      expect(find.text('—'), findsOneWidget);
      expect(find.text('139 minutes'), findsOneWidget);
    });

    testWidgets('dividers frame the blocks', (tester) async {
      await pumpInfo(tester, fullMovie());
      expect(find.byType(Divider), findsNWidgets(3));

      await pumpInfo(tester, fullMovie().copyWith(overview: null));
      expect(find.byType(Divider), findsNWidgets(2));
    });
  });
}
