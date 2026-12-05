import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/widgets/rating_bar/rating_bar.dart';

import '../../../helpers/pump_app.dart';

/// Not filled stars are the ones wrapped in a ColorFiltered.
int emptyStars(WidgetTester tester) => find
    .descendant(
      of: find.byType(RatingBarIndicator),
      matching: find.byType(ColorFiltered),
    )
    .evaluate()
    .length;

Future<void> pumpIndicator(
  WidgetTester tester, {
  required double rating,
  int itemCount = 5,
}) {
  return pumpApp(
    tester,
    RatingBarIndicator(
      rating: rating,
      itemCount: itemCount,
      itemBuilder: (context, index) => const Icon(Icons.star),
    ),
  );
}

void main() {
  group('RatingBarIndicator', () {
    final cases = <double, int>{0: 5, 1: 4, 2.5: 3, 3.5: 2, 4.9: 1, 5: 0};
    cases.forEach((rating, empty) {
      testWidgets('rating $rating leaves $empty empty stars', (tester) async {
        await pumpIndicator(tester, rating: rating);

        expect(emptyStars(tester), empty);
      });
    });

    testWidgets('itemCount sets the number of stars', (tester) async {
      await pumpIndicator(tester, rating: 0, itemCount: 3);
      expect(emptyStars(tester), 3);

      await pumpIndicator(tester, rating: 0, itemCount: 10);
      expect(emptyStars(tester), 10);
    });

    testWidgets('a new rating from the parent is shown', (tester) async {
      await pumpIndicator(tester, rating: 1);
      expect(emptyStars(tester), 4);

      await pumpIndicator(tester, rating: 4);

      expect(emptyStars(tester), 1);
    });
  });
}
