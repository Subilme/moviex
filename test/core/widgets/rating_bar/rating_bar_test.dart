import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/widgets/rating_bar/rating_bar.dart';

import '../../../helpers/pump_app.dart';

/// Stars are drawn the same way for every item, so we count the ones that are
/// NOT filled: they are the only ones wrapped in a ColorFiltered.
int emptyStars(WidgetTester tester) => find
    .descendant(
      of: find.byType(RatingBar),
      matching: find.byType(ColorFiltered),
    )
    .evaluate()
    .length;

/// Every item of the bar has its own GestureDetector.
Finder item(int index) => find
    .descendant(
      of: find.byType(RatingBar),
      matching: find.byType(GestureDetector),
    )
    .at(index);

Future<void> pumpBar(
  WidgetTester tester,
  List<double> updates, {
  double initialRating = 0,
  bool allowHalfRating = false,
  bool ignoreGestures = false,
  double minRating = 0,
}) {
  return pumpApp(
    tester,
    RatingBar.builder(
      itemBuilder: (context, index) => const Icon(Icons.star),
      onRatingUpdate: updates.add,
      initialRating: initialRating,
      allowHalfRating: allowHalfRating,
      ignoreGestures: ignoreGestures,
      minRating: minRating,
    ),
  );
}

void main() {
  group('RatingBar', () {
    testWidgets('starts with the initial rating', (tester) async {
      await pumpBar(tester, [], initialRating: 3);

      expect(emptyStars(tester), 2);
    });

    testWidgets('a rating of zero shows only empty stars', (tester) async {
      await pumpBar(tester, []);

      expect(emptyStars(tester), 5);
    });

    testWidgets('tapping a star reports its position and fills the bar', (
      tester,
    ) async {
      final updates = <double>[];
      await pumpBar(tester, updates);

      await tester.tap(item(3));
      await tester.pump();

      expect(updates, [4.0]);
      expect(emptyStars(tester), 1);
    });

    testWidgets('tapping the first star twice clears the rating', (
      tester,
    ) async {
      final updates = <double>[];
      await pumpBar(tester, updates);

      await tester.tap(item(0));
      await tester.pump();
      await tester.tap(item(0));
      await tester.pump();

      expect(updates, [1.0, 0.0]);
      expect(emptyStars(tester), 5);
    });

    testWidgets('minRating stops the rating from going below it', (
      tester,
    ) async {
      final updates = <double>[];
      await pumpBar(tester, updates, minRating: 1);

      await tester.tap(item(0));
      await tester.pump();
      await tester.tap(item(0));
      await tester.pump();

      expect(updates, [1.0, 1.0]);
    });

    group('half stars', () {
      testWidgets('the left half of a star gives x.5', (tester) async {
        final updates = <double>[];
        await pumpBar(tester, updates, allowHalfRating: true);

        await tester.tapAt(tester.getTopLeft(item(2)) + const Offset(5, 20));
        await tester.pump();

        expect(updates, [2.5]);
      });

      testWidgets('the right half of a star gives a whole number', (
        tester,
      ) async {
        final updates = <double>[];
        await pumpBar(tester, updates, allowHalfRating: true);

        await tester.tapAt(tester.getTopLeft(item(2)) + const Offset(35, 20));
        await tester.pump();

        expect(updates, [3.0]);
      });
    });

    testWidgets('ignoreGestures makes the bar read only', (tester) async {
      final updates = <double>[];
      await pumpBar(tester, updates, initialRating: 2, ignoreGestures: true);

      await tester.tap(item(4), warnIfMissed: false);
      await tester.pump();

      expect(updates, isEmpty);
      expect(emptyStars(tester), 3);
    });

    testWidgets('follows a new initialRating from the parent', (tester) async {
      await pumpBar(tester, [], initialRating: 1);
      expect(emptyStars(tester), 4);

      await pumpBar(tester, [], initialRating: 4);

      expect(emptyStars(tester), 1);
    });
  });
}
