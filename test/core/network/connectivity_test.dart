import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/connectivity.dart';

/// Only the stream is used by [isOnlineProvider]; any other call is an error.
class FakeConnectivity implements Connectivity {
  final controller = StreamController<List<ConnectivityResult>>();

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      controller.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeConnectivity connectivity;
  late List<bool> emitted;

  setUp(() {
    connectivity = FakeConnectivity();
    addTearDown(connectivity.controller.close);

    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [connectivityProvider.overrideWithValue(connectivity)],
    );
    addTearDown(container.dispose);

    emitted = [];
    container.listen<AsyncValue<bool>>(isOnlineProvider, (previous, next) {
      if (next.hasValue) emitted.add(next.requireValue);
    });
  });

  Future<void> emit(List<ConnectivityResult> results) async {
    connectivity.controller.add(results);
    await pumpEventQueue();
  }

  group('isOnlineProvider', () {
    test('is online when any network transport is available', () async {
      await emit([ConnectivityResult.wifi]);

      expect(emitted, [true]);
    });

    test('is offline when the only result is "none"', () async {
      await emit([ConnectivityResult.none]);

      expect(emitted, [false]);
    });

    test('several transports at once still mean online', () async {
      await emit([ConnectivityResult.wifi, ConnectivityResult.mobile]);

      expect(emitted, [true]);
    });

    test('follows the connection going away and coming back', () async {
      await emit([ConnectivityResult.mobile]);
      await emit([ConnectivityResult.none]);
      await emit([ConnectivityResult.wifi]);

      expect(emitted, [true, false, true]);
    });
  });
}
