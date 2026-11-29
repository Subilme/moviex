import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moviex/core/network/dio_exception_extension.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/core/network/result.dart';
import 'package:moviex/core/utils/async_lock.dart';
import 'package:moviex/features/account/data/datasources/account_remote_data_source.dart';
import 'package:moviex/features/account/data/datasources/favorite_local_data_source.dart';
import 'package:moviex/features/account/data/models/account_movie_dto.dart';
import 'package:moviex/features/account/domain/repositories/favorite_repository.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  final remote = ref.watch(accountRemoteDatasourceProvider);
  final local = ref.watch(favoriteLocalDataSourceProvider);
  return FavoriteRepositoryImpl(remote, local);
});

class FavoriteRepositoryImpl(this._remote, this._local)
    implements FavoriteRepository {
  final AccountRemoteDataSource _remote;
  final FavoriteLocalDataSource _local;

  /// Guards read-modify-write sequences over local storage.
  /// Never held during network calls, so toggles stay instant while a sync
  /// is waiting for the network.
  final AsyncLock _lock = AsyncLock();

  Future<Result<void>>? _running;
  bool _needsPull = false;
  bool _needsRerun = false;

  @override
  Stream<List<Movie>> watchFavorites() {
    return _local.watchFavorites().map(
      (e) => [for (final dto in e) dto.toMovie()],
    );
  }

  @override
  Future<Result<void>> toggleFavoriteMovie({
    required Movie movie,
    required bool isFavorite,
  }) {
    return _lock.synchronized<Result<void>>(() async {
      try {
        final pending = {..._local.readPending(), movie.id: isFavorite};
        await _local.writePending(pending);
        final others = _local
            .readFavorites()
            .where((e) => e.id != movie.id)
            .toList();
        await _local.writeFavorites(
          isFavorite ? [...others, AccountMovieDto.fromMovie(movie)] : others,
        );
        return Success(null);
      } catch (e) {
        return Error(const CacheFailure());
      }
    });
  }

  @override
  Future<Result<void>> syncFavorites({bool pull = true}) {
    _needsPull = _needsPull || pull;
    final running = _running;
    if (running != null) {
      _needsRerun = true;
      return running;
    }

    final future = _syncLoop();
    _running = future;
    return future;
  }

  Future<Result<void>> _syncLoop() async {
    Result<void> result;
    do {
      _needsRerun = false;
      final pull = _needsPull;
      _needsPull = false;
      result = await _syncOnce(pull: pull);
    } while (_needsRerun && result.isSuccess);

    // Must happen in the same synchronous step as the check above: otherwise
    // a call arriving in between would join a sync that is already finishing
    // and its change would stay in the queue.
    _running = null;
    return result;
  }

  Future<Result<void>> _syncOnce({required bool pull}) async {
    try {
      await _pushPending();
      if (pull) await _pullRemote();
      return Success(null);
    } on DioException catch (e) {
      return Error(e.toFailure());
    } catch (e) {
      return Error(const UnknownFailure());
    }
  }

  Future<void> _pushPending() async {
    final queued = _local.readPending();

    for (final entry in queued.entries) {
      try {
        await _remote.toggleFavoriteMovie(
          movieId: entry.key,
          isFavorite: entry.value,
        );
      } on DioException catch (e) {
        // Retrying cannot help (e.g. the movie no longer exists on TMDB);
        // drop the change so it does not block the queue forever.
        // Network, 401, 429 and 5xx errors stop the sync and are retried later.
        if (!_isPermanentRejection(e)) rethrow;
      }

      // Remove the entry only if the user has not changed it meanwhile.
      await _lock.synchronized<void>(() async {
        final pending = _local.readPending();
        if (pending[entry.key] == entry.value) {
          pending.remove(entry.key);
          await _local.writePending(pending);
        }
      });
    }
  }

  bool _isPermanentRejection(DioException e) {
    if (e.type != DioExceptionType.badResponse) return false;
    final status = e.response?.statusCode ?? 0;
    return status >= 400 &&
        status < 500 &&
        status != 401 &&
        status != 408 &&
        status != 429;
  }

  Future<void> _pullRemote() async {
    final remote = await _fetchAllRemote();

    // Read the queue only now: it may have grown while the request was running.
    await _lock.synchronized<void>(() async {
      final merged = _merge(
        remote: remote,
        local: _local.readFavorites(),
        pending: _local.readPending(),
      );
      await _local.writeFavorites(merged);
    });
  }

  Future<List<AccountMovieDto>> _fetchAllRemote() async {
    final byId = <int, AccountMovieDto>{};
    var page = 1;
    var totalPages = 1;

    while (page <= totalPages) {
      final data = await _remote.getFavoriteMovies(page: page);
      for (final dto in data.results) {
        byId[dto.id] = dto;
      }
      totalPages = data.totalPages;
      page++;
    }
    return byId.values.toList();
  }

  /// TMDB is the truth, except for changes that are still in the queue:
  /// those win until they are sent.
  List<AccountMovieDto> _merge({
    required List<AccountMovieDto> remote,
    required List<AccountMovieDto> local,
    required Map<int, bool> pending,
  }) {
    final merged = [
      for (final dto in remote)
        if (pending[dto.id] != false) dto,
    ];

    final mergedIds = {for (final dto in merged) dto.id};
    final localById = {for (final dto in local) dto.id: dto};
    for (final entry in pending.entries) {
      final localDto = localById[entry.key];
      if (entry.value && !mergedIds.contains(entry.key) && localDto != null) {
        merged.add(localDto);
      }
    }
    return merged;
  }
}
