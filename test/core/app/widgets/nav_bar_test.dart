import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/app/widgets/nav_bar.dart';

import '../../../helpers/pump_app.dart';

const _active = Color(0xFF00FF00);
const _inactive = Color(0xFFFF0000);

const _items = [
  BottomNavigationBarItem(icon: Icon(Icons.movie), label: 'First'),
  BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Second'),
];

NavBar makeNavBar({
  required void Function(int index) onItemClick,
  int selected = 0,
  EdgeInsets? horizontalPadding,
}) {
  return NavBar(
    items: _items,
    onItemClick: onItemClick,
    backgroundColor: const Color(0xFF123456),
    horizontalPadding: horizontalPadding,
    itemBuilder: (index, item) => NavBarItem(
      isSelected: index == selected,
      tabName: item.label!,
      activeIcon: const Icon(Icons.star),
      inactiveIcon: const Icon(Icons.star_border),
      activeColor: _active,
      inactiveColor: _inactive,
    ),
  );
}

void main() {
  group('NavBarItem', () {
    Future<void> pumpItem(WidgetTester tester, {required bool isSelected}) =>
        pumpApp(
          tester,
          NavBarItem(
            isSelected: isSelected,
            tabName: 'Tab',
            activeIcon: const Icon(Icons.star),
            inactiveIcon: const Icon(Icons.star_border),
            activeColor: _active,
            inactiveColor: _inactive,
          ),
        );

    testWidgets('a selected item shows the active icon and color', (
      tester,
    ) async {
      await pumpItem(tester, isSelected: true);

      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.byIcon(Icons.star_border), findsNothing);
      expect(tester.widget<Text>(find.text('Tab')).style?.color, _active);
    });

    testWidgets('an item that is not selected shows the inactive ones', (
      tester,
    ) async {
      await pumpItem(tester, isSelected: false);

      expect(find.byIcon(Icons.star_border), findsOneWidget);
      expect(find.byIcon(Icons.star), findsNothing);
      expect(tester.widget<Text>(find.text('Tab')).style?.color, _inactive);
    });
  });

  group('NavBar', () {
    testWidgets('builds one item for every entry', (tester) async {
      await pumpApp(tester, makeNavBar(onItemClick: (_) {}));

      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
      expect(find.byType(NavBarItem), findsNWidgets(2));
    });

    testWidgets('only the selected item looks selected', (tester) async {
      await pumpApp(tester, makeNavBar(onItemClick: (_) {}, selected: 1));

      expect(tester.widget<Text>(find.text('First')).style?.color, _inactive);
      expect(tester.widget<Text>(find.text('Second')).style?.color, _active);
    });

    testWidgets('tapping an item reports its index', (tester) async {
      final taps = <int>[];
      await pumpApp(tester, makeNavBar(onItemClick: taps.add));

      await tester.tap(find.text('Second'));
      await tester.pump();
      await tester.tap(find.text('First'));
      await tester.pump();

      expect(taps, [1, 0]);
    });

    testWidgets('has the fixed height', (tester) async {
      await pumpApp(tester, makeNavBar(onItemClick: (_) {}));

      expect(tester.getSize(find.byType(NavBar)).height, kNavBarHeight);
    });

    testWidgets('uses the given background color', (tester) async {
      await pumpApp(tester, makeNavBar(onItemClick: (_) {}));

      final box = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(NavBar),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(box.color, const Color(0xFF123456));
    });

    testWidgets('keeps 5% of the screen width free on each side by default', (
      tester,
    ) async {
      await pumpApp(tester, makeNavBar(onItemClick: (_) {}));

      final screenWidth =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final firstItemLeft = tester.getTopLeft(find.byType(InkWell).first).dx;
      expect(firstItemLeft, closeTo(screenWidth * 0.05, 0.01));
    });

    testWidgets('a custom horizontal padding replaces the default one', (
      tester,
    ) async {
      await pumpApp(
        tester,
        makeNavBar(
          onItemClick: (_) {},
          horizontalPadding: const EdgeInsets.only(left: 10, right: 10),
        ),
      );

      expect(tester.getTopLeft(find.byType(InkWell).first).dx, 10);
    });
  });
}
