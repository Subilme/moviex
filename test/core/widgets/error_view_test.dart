import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/widgets/error_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('ErrorView', () {
    testWidgets('shows the message and a warning icon', (tester) async {
      await pumpApp(tester, const ErrorView(message: 'Something broke'));

      expect(find.text('Something broke'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('has no Retry button when there is nothing to retry', (
      tester,
    ) async {
      await pumpApp(tester, const ErrorView(message: 'Something broke'));

      expect(find.text('Retry'), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('the Retry button calls onRetry', (tester) async {
      var retries = 0;
      await pumpApp(
        tester,
        ErrorView(message: 'Something broke', onRetry: () => retries++),
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'Retry'));
      await tester.pump();

      expect(retries, 1);
    });
  });
}
