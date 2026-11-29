import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:moviex/features/account/data/models/account_movie_dto.dart';
import 'package:moviex/features/account/presentation/providers/favorite_box_provider.dart';

final favoriteLocalDataSourceProvider = Provider<FavoriteLocalDataSource>((
  Ref ref,
) {
  final box = ref.watch(favoritesBoxProvider).requireValue;
  return FavoriteLocalDataSource(box);
});

class FavoriteLocalDataSource(this._box) {
  static const _moviesKey = 'movies';
  static const _pendingKey = 'pending';

  final Box<String> _box;

  /// Emits the current list right away and then after every change.
  Stream<List<AccountMovieDto>> watchFavorites() {
    late final StreamController<List<AccountMovieDto>> controller;
    StreamSubscription<BoxEvent>? subscription;

    controller = StreamController<List<AccountMovieDto>>(
      onListen: () {
        // Subscribe first, then emit: no change can slip in between.
        subscription = _box.watch(key: _moviesKey).listen((_) {
          controller.add(readFavorites());
        });
        controller.add(readFavorites());
      },
      onCancel: () => subscription?.cancel(),
    );

    return controller.stream;
  }

  // Reads are defensive: a damaged cache must not break the app.
  // For `movies` this is safe because the next sync restores it from TMDB.
  List<AccountMovieDto> readFavorites() {
    final raw = _box.get(_moviesKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => AccountMovieDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeFavorites(List<AccountMovieDto> movies) {
    final json = jsonEncode([for (final movie in movies) movie.toJson()]);
    return _box.put(_moviesKey, json);
  }

  Map<int, bool> readPending() {
    final raw = _box.get(_pendingKey);
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in map.entries)
          int.parse(entry.key): entry.value as bool,
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> writePending(Map<int, bool> pending) {
    final json = jsonEncode({
      for (final entry in pending.entries) entry.key.toString(): entry.value,
    });
    return _box.put(_pendingKey, json);
  }
}
