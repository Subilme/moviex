import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';

/// Changes the size of the test screen (in logical pixels) for this test.
///
/// Lazy lists only build what is on screen. A wide or tall screen makes a
/// test see all the items without scrolling.
void useScreen(WidgetTester tester, {double width = 800, double height = 600}) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
