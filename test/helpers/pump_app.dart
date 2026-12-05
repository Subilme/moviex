import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/core/theme/app_theme.dart';

/// Shows [child] inside the pieces every screen of the app needs: Riverpod,
/// the app theme (dark, like in production), a Material app and a Scaffold.
///
/// The child is aligned to the top left corner, so it gets *loose*
/// constraints and keeps its natural size. Without that, a Scaffold body
/// forces the child to fill the whole screen, and size checks mean nothing.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: appTheme,
        home: Scaffold(
          body: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    ),
  );
}
