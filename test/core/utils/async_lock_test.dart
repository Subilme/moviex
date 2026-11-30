import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/utils/async_lock.dart';

void main() {
  group('AsyncLock', () {
    test('runs actions strictly one after another', () async {
      final lock = AsyncLock();
      final log = <String>[];

      final first = lock.synchronized(() async {
        log.add('first start');
        await Future<void>.delayed(const Duration(milliseconds: 10));
        log.add('first end');
      });
      final second = lock.synchronized(() async {
        log.add('second start');
      });

      await Future.wait([first, second]);

      expect(log, ['first start', 'first end', 'second start']);
    });

    test('returns the value of the action', () async {
      final lock = AsyncLock();
      expect(await lock.synchronized(() async => 42), 42);
    });

    test('a failing action does not block the next one', () async {
      final lock = AsyncLock();

      final failing = lock.synchronized<void>(() async {
        throw StateError('boom');
      });
      final next = lock.synchronized(() async => 'ok');

      await expectLater(failing, throwsStateError);
      expect(await next, 'ok');
    });
  });
}
