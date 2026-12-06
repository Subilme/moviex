import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/widgets/error_view.dart';
import 'package:moviex/features/movies/domain/entities/cast_member.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/presentation/movie_detail/pages/movie_detail_page.dart';
import 'package:moviex/features/movies/presentation/movie_detail/widgets/movie_detail_actions.dart';
import 'package:moviex/features/movies/presentation/movie_detail/widgets/movie_detail_cast_crew_list.dart';
import 'package:moviex/features/movies/presentation/movie_detail/widgets/movie_detail_header.dart';
import 'package:moviex/features/movies/presentation/movie_detail/widgets/movie_info_section.dart';
import 'package:moviex/features/movies/presentation/movie_detail/widgets/movie_overview.dart';

import '../../../../../helpers/fake_favorites_notifier.dart';
import '../../../../../helpers/fake_movie_detail_notifier.dart';
import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';
import '../../../../../helpers/pump_async.dart';
import '../../../../../helpers/stub_network_images.dart';

// The spinner animates forever: use `pump()`, not `pumpAndSettle()`.
//
// Going back needs a router (`context.pop`), so navigation is covered by the
// router tests, not here.

Movie fullMovie() => testMovie(550).copyWith(
  title: 'Fight Club',
  overview: 'A man starts a club.',
  releaseDate: '1999-10-15',
  runtime: 139,
  cast: const [
    CastMember(
      department: 'Acting',
      id: 1,
      name: 'Edward Norton',
      originalName: 'Edward Norton',
      castId: 1,
      character: 'Narrator',
      creditId: 'c1',
    ),
  ],
);

void main() {
  late FavoritesHarness favorites;
  late MovieDetailHarness detail;

  setUp(() {
    favorites = FavoritesHarness();
    detail = MovieDetailHarness();
  });

  Future<void> pumpPage(WidgetTester tester) => pumpApp(
    tester,
    const MovieDetailPage(movieId: 550),
    overrides: [favorites.override, detail.override],
  );

  group('MovieDetailPage', () {
    testWidgetsWithStubbedImages('shows a spinner while the movie loads', (
      tester,
    ) async {
      await pumpPage(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(MovieDetailHeader), findsNothing);
    });

    testWidgetsWithStubbedImages(
      'asks for the movie with the id it was given',
      (tester) async {
        await pumpPage(tester);

        expect(detail.notifier?.movieId, 550);
      },
    );

    testWidgetsWithStubbedImages('shows every part of the movie', (
      tester,
    ) async {
      await pumpPage(tester);

      detail.complete(fullMovie());
      await tester.pumpAsync();

      expect(find.byType(MovieDetailHeader), findsOneWidget);
      expect(find.byType(MovieOverview), findsOneWidget);
      expect(find.byType(MovieDetailActions), findsOneWidget);
      expect(find.byType(MovieInfoSection), findsOneWidget);
      expect(find.byType(MovieDetailCastCrewList), findsOneWidget);
      expect(find.text('Fight Club'), findsOneWidget);
      expect(find.text('A man starts a club.'), findsOneWidget);
      expect(find.text('Edward Norton'), findsOneWidget);
    });

    testWidgetsWithStubbedImages('the content scrolls', (tester) async {
      await pumpPage(tester);
      detail.complete(fullMovie());
      await tester.pumpAsync();

      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    group('when loading fails', () {
      testWidgetsWithStubbedImages('shows the message and a Retry button', (
        tester,
      ) async {
        await pumpPage(tester);

        detail.fail(const FailureException(NotFoundFailure()));
        await tester.pumpAsync();

        expect(find.byType(ErrorView), findsOneWidget);
        expect(find.text('Not found'), findsOneWidget);
        expect(find.widgetWithText(ElevatedButton, 'Retry'), findsOneWidget);
        expect(find.byType(MovieDetailHeader), findsNothing);
      });

      testWidgetsWithStubbedImages('Retry asks the notifier to refresh', (
        tester,
      ) async {
        await pumpPage(tester);
        detail.fail(const FailureException(NotFoundFailure()));
        await tester.pumpAsync();

        await tester.tap(find.widgetWithText(ElevatedButton, 'Retry'));
        await tester.pump();

        expect(detail.notifier?.refreshes, 1);
      });
    });
  });
}
