import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moviex/features/account/data/repositories/favorite_repository_impl.dart';
import 'package:moviex/features/account/domain/repositories/favorite_repository.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';

final watchFavoriteMoviesUsecaseProvider =
    Provider.autoDispose<WatchFavoriteMoviesUsecase>((Ref ref) {
      final repository = ref.watch(favoriteRepositoryProvider);
      return WatchFavoriteMoviesUsecase(repository);
    });

class WatchFavoriteMoviesUsecase {
  WatchFavoriteMoviesUsecase(this._repository);

  final FavoriteRepository _repository;

  Stream<List<Movie>> call() => _repository.watchFavorites();
}
