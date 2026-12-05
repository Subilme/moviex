import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/widgets/skeleton_loader/list_skeleton_loader.dart';
import 'package:moviex/core/widgets/skeleton_loader/skeleton_loader.dart';

import '../../../helpers/pump_app.dart';

// The loaders animate forever: never use `pumpAndSettle` here.

void main() {
  group('ListSkeletonLoader', () {
    testWidgets('is at least as tall as the card', (tester) async {
      await pumpApp(tester, const ListSkeletonLoader());

      expect(
        tester.getSize(find.byType(ListSkeletonLoader)).height,
        greaterThanOrEqualTo(220),
      );
    });

    testWidgets('placeholders fill the height of the list', (tester) async {
      await pumpApp(tester, const ListSkeletonLoader(width: 100, height: 150));

      final list = tester.getSize(find.byType(ListSkeletonLoader));
      final item = tester.getSize(find.byType(SkeletonLoader).first);

      expect(item.width, 100);
      // A horizontal ListView forces its items to its own height.
      expect(item.height, list.height);
      // The list leaves at least the requested height for the card.
      expect(list.height, greaterThanOrEqualTo(150));
    });

    testWidgets('shows ten placeholders', (tester) async {
      // A wide screen, so that the lazy list builds all of them at once.
      tester.view.physicalSize = const Size(3000, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpApp(tester, const ListSkeletonLoader());

      expect(find.byType(SkeletonLoader), findsNWidgets(10));
    });
  });
}
