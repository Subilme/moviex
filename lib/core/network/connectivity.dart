import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final connectivityProvider = Provider<Connectivity>((Ref ref) {
  return Connectivity();
});

/// Emits `true` when the device has any network transport and `false` when
/// it has none.
///
/// A network transport does not guarantee internet access, so this is only
/// a hint to *try* syncing; real failures are still handled by the sync itself.
final isOnlineProvider = StreamProvider<bool>((Ref ref) {
  final connectivity = ref.watch(connectivityProvider);
  return connectivity.onConnectivityChanged.map(
    (results) => !results.contains(ConnectivityResult.none),
  );
});
