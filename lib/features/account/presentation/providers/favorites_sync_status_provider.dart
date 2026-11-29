import 'package:flutter_riverpod/flutter_riverpod.dart';

enum FavoritesSyncStatus {
  /// Everything is sent and up to date (or nothing has been tried yet).
  idle,
  syncing,

  /// The last attempt failed because there is no connection.
  offline,

  /// The last attempt failed for another reason (server, auth, rate limit).
  failed,
}

final favoritesSyncStatusProvider =
    NotifierProvider<FavoritesSyncStatusNotifier, FavoritesSyncStatus>(
      FavoritesSyncStatusNotifier.new,
    );

class FavoritesSyncStatusNotifier extends Notifier<FavoritesSyncStatus> {
  @override
  FavoritesSyncStatus build() => FavoritesSyncStatus.idle;

  void setStatus(FavoritesSyncStatus status) => state = status;
}
