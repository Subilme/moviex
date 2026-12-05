import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/widgets/skeleton_loader/skeleton_loader.dart';

import '../../../helpers/pump_app.dart';

// The loader animates forever, so `pumpAndSettle` would never finish:
// always move time forward with `pump(duration)`.

Container boxOf(WidgetTester tester) => tester.widget<Container>(
  find.descendant(
    of: find.byType(SkeletonLoader),
    matching: find.byType(Container),
  ),
);

LinearGradient gradientOf(WidgetTester tester) =>
    (boxOf(tester).decoration! as BoxDecoration).gradient! as LinearGradient;

void main() {
  group('SkeletonLoader', () {
    testWidgets('has the requested size', (tester) async {
      await pumpApp(tester, const SkeletonLoader(width: 100, height: 20));

      expect(tester.getSize(find.byType(SkeletonLoader)), const Size(100, 20));
    });

    testWidgets('uses the given border radius', (tester) async {
      await pumpApp(
        tester,
        SkeletonLoader(
          width: 100,
          height: 20,
          borderRadius: BorderRadius.circular(20),
        ),
      );

      final decoration = boxOf(tester).decoration! as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(20));
    });

    testWidgets('the shimmer moves over time', (tester) async {
      await pumpApp(tester, const SkeletonLoader(width: 100, height: 20));
      final before = gradientOf(tester).begin;

      await tester.pump(const Duration(milliseconds: 750));
      final after = gradientOf(tester).begin;

      expect(after, isNot(before));
      expect(tester.takeException(), isNull);
    });

    testWidgets('can be removed while animating', (tester) async {
      await pumpApp(tester, const SkeletonLoader(width: 100, height: 20));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.pumpWidget(const SizedBox());

      expect(tester.takeException(), isNull);
    });
  });
}
