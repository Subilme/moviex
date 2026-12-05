import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/theme/app_theme.dart';
import 'package:moviex/core/widgets/card_widget.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('CardWidget', () {
    testWidgets('shows its child', (tester) async {
      await pumpApp(tester, const CardWidget(child: Text('inside')));

      expect(
        find.descendant(
          of: find.byType(CardWidget),
          matching: find.text('inside'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('wraps the child with padding and a border on every side', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const CardWidget(child: SizedBox(width: 100, height: 50)),
      );

      // Border.all(...) has a default width of 1 logical pixel on each side.
      const borderWidth = 1.0;
      const inset = AppSpacing.s12 + borderWidth;

      expect(
        tester.getSize(find.byType(CardWidget)),
        const Size(100 + 2 * inset, 50 + 2 * inset),
      );
    });
  });
}
