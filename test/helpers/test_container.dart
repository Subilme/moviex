import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:moviex/core/network/api_client.dart';
import 'package:moviex/core/providers/providers.dart';
import 'package:moviex/core/providers/tmdb_credentials.dart';

const testAccountId = 1;

/// A [ProviderContainer] whose network is the given [dio].
///
/// Only the edges of the app are replaced (credentials, Dio, Hive box);
/// data sources, repositories, use cases and notifiers are the real ones.
Future<ProviderContainer> makeContainer({
  required Dio dio,
  Box<String>? favoritesBox,
  List<Override> overrides = const [],
}) async {
  final container = ProviderContainer(
    // Same as in main.dart: a failed provider must report its error at once
    // instead of being retried with a delay (Riverpod 3 retries by default).
    retry: (retryCount, error) => null,
    overrides: [
      // `String.fromEnvironment` cannot be set at runtime: replace the provider.
      tmdbCredentialsProvider.overrideWithValue(
        const TmdbCredentials(
          apiKey: 'test-key',
          accessToken: 'test-token',
          accountId: testAccountId,
        ),
      ),
      apiClientProvider.overrideWithValue(dio),
      if (favoritesBox != null)
        favoritesBoxProvider.overrideWith((ref) => favoritesBox),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);

  // FavoriteLocalDataSource uses `.requireValue`, so the box must be loaded.
  if (favoritesBox != null) {
    await container.read(favoritesBoxProvider);
  }
  return container;
}

/// Opens a real Hive box in a temporary folder and cleans it up after the test.
Future<Box<String>> openTestBox() async {
  final dir = await Directory.systemTemp.createTemp('moviex_hive_');
  Hive.init(dir.path);
  final box = await Hive.openBox<String>('favorites_test');
  addTearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });
  return box;
}
