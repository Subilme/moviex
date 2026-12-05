import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/widgets/empty_state_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('EmptyStateView', () {
    testWidgets('shows the message and the default icon', (tester) async {
      await pumpApp(tester, const EmptyStateView(message: 'Nothing here'));

      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.byIcon(Icons.movie_outlined), findsOneWidget);
    });

    testWidgets('shows the given icon instead of the default one', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const EmptyStateView(
          message: 'No favorites',
          icon: Icons.favorite_border,
        ),
      );

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.byIcon(Icons.movie_outlined), findsNothing);
    });

    group('the action button needs both a callback and a text', () {
      testWidgets('neither', (tester) async {
        await pumpApp(tester, const EmptyStateView(message: 'm'));

        expect(find.byType(ElevatedButton), findsNothing);
      });

      testWidgets('only the callback', (tester) async {
        await pumpApp(tester, EmptyStateView(message: 'm', onAction: () {}));

        expect(find.byType(ElevatedButton), findsNothing);
      });

      testWidgets('only the text', (tester) async {
        await pumpApp(
          tester,
          const EmptyStateView(message: 'm', actionText: 'Go'),
        );

        expect(find.byType(ElevatedButton), findsNothing);
        expect(find.text('Go'), findsNothing);
      });
    });

    testWidgets('the button shows the text and calls the action', (
      tester,
    ) async {
      var taps = 0;
      await pumpApp(
        tester,
        EmptyStateView(
          message: 'Nothing here',
          actionText: 'Try again',
          onAction: () => taps++,
        ),
      );

      expect(find.widgetWithText(ElevatedButton, 'Try again'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(taps, 1);
    });
  });
}
