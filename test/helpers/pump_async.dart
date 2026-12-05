import 'package:flutter_test/flutter_test.dart';

extension PumpAsync on WidgetTester {
  /// Delivers results that arrive "later" (a completed Future, a new stream
  /// value) and then builds the frame they ask for.
  ///
  /// Why not a plain `pump()`: it builds a frame only if one is already
  /// scheduled, and delivers pending async results (microtasks) only
  /// afterwards. A result that arrives in between schedules a frame that no one
  /// builds, so the screen still shows the old state. `pump(Duration.zero)`
  /// delivers the pending results first, and the second `pump()` is a safety
  /// net for results that need one more round.
  Future<void> pumpAsync() async {
    await pump(Duration.zero);
    await pump();
  }
}
