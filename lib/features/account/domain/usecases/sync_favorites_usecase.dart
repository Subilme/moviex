import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moviex/core/network/result.dart';
import 'package:moviex/features/account/data/repositories/favorite_repository_impl.dart';
import 'package:moviex/features/account/domain/repositories/favorite_repository.dart';

final syncFavoritesUsecaseProvider = Provider.autoDispose<SyncFavoritesUsecase>(
  (Ref ref) {
    final repository = ref.watch(favoriteRepositoryProvider);
    return SyncFavoritesUsecase(repository);
  },
);

class SyncFavoritesUsecase(this._repository) {
  final FavoriteRepository _repository;

  Future<Result<void>> call({bool pull = true}) =>
      _repository.syncFavorites(pull: pull);
}
