import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/widgets/error_view.dart';
import 'package:moviex/core/widgets/rating_bar/rating_bar.dart';
import 'package:moviex/features/account/domain/entities/rated_movie.dart';
import 'package:moviex/features/account/presentation/widgets/last_rated_movies_list.dart';

import '../../../../helpers/fake_account_providers.dart';
import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_async.dart';

RatedMovie rated(int id, double rating) =>
    RatedMovie(movie: testMovie(id), rating: rating);

void main() {
  late AccountHarness account;

  setUp(() => account = AccountHarness());

  Future<void> pumpList(WidgetTester tester) => pumpApp(
    tester,
    const LastRatedMoviesList(),
    overrides: account.overrides,
  );

  group('LastRatedMoviesList', () {
    testWidgets('shows nothing while loading', (tester) async {
      await pumpList(tester);

      expect(find.text('Последние оценки'), findsNothing);
      expect(find.byType(RatingBarIndicator), findsNothing);
    });

    testWidgets('shows nothing when nothing was rated', (tester) async {
      await pumpList(tester);

      account.completeRated([]);
      await tester.pumpAsync();

      expect(find.text('Последние оценки'), findsNothing);
    });

    testWidgets('shows the title and a row for every rated movie', (
      tester,
    ) async {
      await pumpList(tester);

      account.completeRated([rated(1, 8.0), rated(2, 5.5)]);
      await tester.pumpAsync();

      expect(find.text('Последние оценки'), findsOneWidget);
      expect(find.text('Movie 1'), findsOneWidget);
      expect(find.text('Movie 2'), findsOneWidget);
      expect(find.byType(RatingBarIndicator), findsNWidgets(2));
    });

    testWidgets('every row shows its own rating out of ten stars', (
      tester,
    ) async {
      await pumpList(tester);

      account.completeRated([rated(1, 8.0), rated(2, 5.5)]);
      await tester.pumpAsync();

      final indicators = tester
          .widgetList<RatingBarIndicator>(find.byType(RatingBarIndicator))
          .toList();
      expect([for (final i in indicators) i.rating], [8.0, 5.5]);
      expect([for (final i in indicators) i.itemCount], [10, 10]);
    });

    testWidgets('shows the error message when loading fails', (tester) async {
      await pumpList(tester);

      account.failRated(const FailureException(RateLimitFailure()));
      await tester.pumpAsync();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Rate limit error'), findsOneWidget);
    });
  });
}
