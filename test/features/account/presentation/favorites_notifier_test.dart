import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:moviex/core/network/connectivity.dart';
import 'package:moviex/features/account/presentation/providers/favorites_notifier.dart';
import 'package:moviex/features/account/presentation/providers/favorites_sync_status_provider.dart';

import '../../../helpers/fake_dio_adapter.dart';
import '../../../helpers/fake_favorites_server.dart';
import '../../../helpers/fixtures.dart';
import '../../../helpers/test_container.dart';
import '../../../helpers/wait_until.dart';

void main() {
  late Box<String> box;
  late FakeFavoritesServer server;
  late FakeHttpClientAdapter adapter;
  late StreamController<bool> online;
  late ProviderContainer container;

  setUp(() async {
    box = await openTestBox();
    server = FakeFavoritesServer();
    adapter = FakeHttpClientAdapter(server.handle);
    online = StreamController<bool>();
    addTearDown(() => unawaited(online.close()));
  });

  /// Builds the notifier the way the app does. The first sync starts at once,
  /// so configure [server] BEFORE calling this.
  Future<FavoritesNotifier> start({
    void Function(FavoritesSyncStatus status)? onStatus,
  }) async {
    container = await makeContainer(
      dio: makeTestDio(adapter),
      favoritesBox: box,
      overrides: [
        // The test decides when the "device" goes online or offline.
        isOnlineProvider.overrideWith((ref) => online.stream),
      ],
    );
    if (onStatus != null) {
      container.listen(
        favoritesSyncStatusProvider,
        (previous, next) => onStatus(next),
      );
    }
    // Keep the notifier alive and wait for its first value (the local box).
    container.listen(favoritesNotifierProvider, (previous, next) {});
    await container.read(favoritesNotifierProvider.future);
    return container.read(favoritesNotifierProvider.notifier);
  }

  Set<int>? favoriteIds() =>
      container.read(favoritesNotifierProvider).value?.keys.toSet();
  FavoritesSyncStatus status() => container.read(favoritesSyncStatusProvider);
  Future<void> settle() => waitUntil(
    () => status() == FavoritesSyncStatus.idle,
    reason: 'sync status to become idle',
  );

  group('FavoritesNotifier', () {
    test('refreshes from TMDB right after start', () async {
      server.remoteIds = [1, 2];

      await start();

      await waitUntil(
        () => favoriteIds()?.length == 2,
        reason: 'favorites to be pulled',
      );
      expect(favoriteIds(), {1, 2});
      await settle();
    });

    test('the sync status goes syncing -> idle', () async {
      final statuses = <FavoritesSyncStatus>[];

      await start(onStatus: statuses.add);
      await waitUntil(
        () => statuses.isNotEmpty && statuses.last == FavoritesSyncStatus.idle,
      );

      expect(statuses, [FavoritesSyncStatus.syncing, FavoritesSyncStatus.idle]);
    });

    test('toggle adds a favorite and sends it to TMDB', () async {
      final notifier = await start();
      await settle();

      await notifier.toggle(testMovie(1));

      await waitUntil(() => favoriteIds()?.contains(1) ?? false);
      await waitUntil(() => server.remoteIds.contains(1));
      await settle();
      expect(server.posted.single['favorite'], isTrue);
    });

    test('toggle removes a movie that is already a favorite', () async {
      server.remoteIds = [1];
      final notifier = await start();
      await waitUntil(() => favoriteIds()?.contains(1) ?? false);
      await settle();

      await notifier.toggle(testMovie(1));

      await waitUntil(() => favoriteIds()?.isEmpty ?? false);
      await waitUntil(() => server.remoteIds.isEmpty);
      await settle();
      expect(server.posted.single['favorite'], isFalse);
    });

    test('isFavoriteProvider follows the favorites', () async {
      final notifier = await start();
      await settle();
      expect(container.read(isFavoriteProvider(1)), isFalse);

      await notifier.toggle(testMovie(1));
      await waitUntil(() => container.read(isFavoriteProvider(1)));

      expect(container.read(isFavoriteProvider(2)), isFalse);
      await settle();
    });

    test('works offline and syncs when the connection returns', () async {
      server.online = false;
      final notifier = await start();
      await waitUntil(() => status() == FavoritesSyncStatus.offline);

      await notifier.toggle(testMovie(1));

      // The user already sees the favorite, TMDB knows nothing yet.
      await waitUntil(() => favoriteIds()?.contains(1) ?? false);
      expect(server.remoteIds, isEmpty);

      server.online = true;
      online
        ..add(false)
        ..add(true); // "back online" is what triggers the sync
      await waitUntil(() => server.remoteIds.contains(1));
      await settle();
      expect(favoriteIds(), {1});
    });

    test('a server error sets the failed status', () async {
      final notifier = await start();
      await settle();
      server.postStatus = 500;

      await notifier.toggle(testMovie(1));

      await waitUntil(() => status() == FavoritesSyncStatus.failed);
      expect(favoriteIds(), {1}); // still shown, it stays queued
    });

    test('refresh pulls the latest list from TMDB', () async {
      final notifier = await start();
      await settle();
      server.remoteIds = [3];

      await notifier.refresh();

      await waitUntil(() => favoriteIds()?.contains(3) ?? false);
      await settle();
    });
  });

  group('FavoritesSyncStatusNotifier', () {
    test('starts idle and keeps the status it is given', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(
        container.read(favoritesSyncStatusProvider),
        FavoritesSyncStatus.idle,
      );

      container
          .read(favoritesSyncStatusProvider.notifier)
          .setStatus(FavoritesSyncStatus.offline);

      expect(
        container.read(favoritesSyncStatusProvider),
        FavoritesSyncStatus.offline,
      );
    });
  });
}
