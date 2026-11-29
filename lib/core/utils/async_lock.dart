import 'dart:async';

/// Runs async actions strictly one after another.
///
/// Used to protect read-modify-write sequences over local storage:
/// Hive applies a `put` asynchronously, so two interleaved sequences
/// could otherwise overwrite each other's changes.
class AsyncLock {
  Future<void> _tail = Future<void>.value();

  Future<T> synchronized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    final previous = _tail;

    // The next action starts after this one finishes, even if it fails.
    _tail = completer.future.then<void>((_) {}, onError: (_) {});

    previous.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });

    return completer.future;
  }
}
