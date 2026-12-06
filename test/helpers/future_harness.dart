import 'dart:async';

/// A Future the test completes by hand.
///
/// Two traps this class avoids:
/// * `late`: the Completer is created on first use, INSIDE the test. A
///   Completer made in `setUp` lives outside the zone `testWidgets` runs in,
///   and `tester.pump()` never delivers its result.
/// * `ignore()`: failing the Future before anyone listens to it must not be
///   reported as an unhandled error. Whoever listens later still gets it.
class FutureHarness<T> {
  late final _completer = Completer<T>()..future.ignore();

  Future<T> get future => _completer.future;

  void complete(T value) => _completer.complete(value);

  void fail(Object error) => _completer.completeError(error);
}
