import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moviex/core/network/connectivity.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/network/result.dart';
import 'package:moviex/features/account/domain/usecases/sync_favorites_usecase.dart';
import 'package:moviex/features/account/domain/usecases/toggle_favorite_usecase.dart';
import 'package:moviex/features/account/domain/usecases/watch_favorite_movies_usecase.dart';
import 'package:moviex/features/account/presentation/providers/favorites_sync_status_provider.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';

final favoritesNotifierProvider =
    StreamNotifierProvider<FavoritesNotifier, Map<int, Movie>>(
      FavoritesNotifier.new,
    );

final isFavoriteProvider = Provider.family<bool, int>((ref, movieId) {
  final favorites = ref.watch(favoritesNotifierProvider).value;
  return favorites?.containsKey(movieId) ?? false;
});

class FavoritesNotifier extends StreamNotifier<Map<int, Movie>> {
  @override
  Stream<Map<int, Movie>> build() {
    // Connection is back -> send queued changes and refresh.
    ref.listen<AsyncValue<bool>>(isOnlineProvider, (previous, next) {
      final wasOnline = previous?.value ?? false;
      if (next.value == true && !wasOnline) unawaited(sync());
    });

    // First sync after start. A microtask, because a provider must not
    // change other providers while it is being built.
    unawaited(Future<void>.microtask(sync));

    final movies = ref.watch(watchFavoriteMoviesUsecaseProvider)();
    return movies.map((list) => {for (final m in list) m.id: m});
  }

  /// Works offline: the change is saved locally and queued for TMDB.
  Future<void> toggle(Movie movie) async {
    final isFavorite = state.value?.containsKey(movie.id) ?? false;

    final usecase = ref.read(toggleFavoriteUsecaseProvider);
    final result = await usecase(movie: movie, isFavorite: !isFavorite);
    if (result is Error) {
      throw FailureException(result.failure);
    }

    // Only send the queue: a full refresh after every tap would be wasteful.
    unawaited(sync(pull: false));
  }

  Future<void> refresh() => sync();

  Future<void> sync({bool pull = true}) async {
    final status = ref.read(favoritesSyncStatusProvider.notifier);
    status.setStatus(FavoritesSyncStatus.syncing);

    final usecase = ref.read(syncFavoritesUsecaseProvider);
    final result = await usecase(pull: pull);

    if (!ref.mounted) return;
    status.setStatus(
      result.when(
        success: (_) => FavoritesSyncStatus.idle,
        error: (failure) => failure is NetworkFailure
            ? FavoritesSyncStatus.offline
            : FavoritesSyncStatus.failed,
      ),
    );
  }
}
