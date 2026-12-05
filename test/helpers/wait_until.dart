import 'package:flutter_test/flutter_test.dart';

/// Waits (in real time) until [condition] becomes true.
///
/// Needed when the code under test does real I/O (Hive writes files), because
/// `pumpEventQueue` only spins the event loop a fixed number of times and
/// cannot know when the disk has finished.
Future<void> waitUntil(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 5),
  String reason = 'condition',
}) async {
  final stopwatch = Stopwatch()..start();
  while (!condition()) {
    if (stopwatch.elapsed > timeout) {
      fail('Timed out after $timeout waiting for $reason');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}
