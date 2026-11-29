import 'package:moviex/core/network/result.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';

abstract interface class FavoriteRepository {
  /// Favorites from local storage: emits the current list immediately
  /// and then after every change. Works without network.
  Stream<List<Movie>> watchFavorites();

  /// Applies the change locally right away and queues it for TMDB.
  /// Never needs network, so it fails only if local storage fails.
  Future<Result<void>> toggleFavoriteMovie({
    required Movie movie,
    required bool isFavorite,
  });

  /// Sends queued changes to TMDB. With [pull] it also refreshes
  /// the local list from TMDB afterwards.
  Future<Result<void>> syncFavorites({bool pull = true});
}
