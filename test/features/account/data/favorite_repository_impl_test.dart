import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/features/account/data/datasources/account_remote_data_source.dart';
import 'package:moviex/features/account/data/datasources/favorite_local_data_source.dart';
import 'package:moviex/features/account/data/models/account_movie_dto.dart';
import 'package:moviex/features/account/data/repositories/favorite_repository_impl.dart';

import '../../../helpers/fake_dio_adapter.dart';
import '../../../helpers/fake_favorites_server.dart';
import '../../../helpers/fixtures.dart';
import '../../../helpers/result_helpers.dart';
import '../../../helpers/test_container.dart';

void main() {
  late Box<String> box;
  late FavoriteLocalDataSource local;
  late FakeFavoritesServer server;
  late FakeHttpClientAdapter adapter;
  late FavoriteRepositoryImpl repo;

  setUp(() async {
    box = await openTestBox();
    local = FavoriteLocalDataSource(box);
    server = FakeFavoritesServer();
    adapter = FakeHttpClientAdapter(server.handle);
    repo = FavoriteRepositoryImpl(
      AccountRemoteDataSource(makeTestDio(adapter), testAccountId),
      local,
    );
  });

  Set<int> localIds() => {for (final m in local.readFavorites()) m.id};
  int getRequests() => adapter.calls.where((c) => c.startsWith('GET')).length;

  group('toggleFavoriteMovie', () {
    test(
      'works without network: saves locally and queues the change',
      () async {
        server.online = false;

        final result = await repo.toggleFavoriteMovie(
          movie: testMovie(1),
          isFavorite: true,
        );

        expectSuccess(result);
        expect(localIds(), {1});
        expect(local.readPending(), {1: true});
      },
    );

    test('removing a favorite queues the removal', () async {
      await repo.toggleFavoriteMovie(movie: testMovie(1), isFavorite: true);
      await repo.toggleFavoriteMovie(movie: testMovie(1), isFavorite: false);

      expect(localIds(), isEmpty);
      expect(local.readPending(), {1: false});
    });

    test('a broken local storage becomes CacheFailure', () async {
      await box.close();

      final result = await repo.toggleFavoriteMovie(
        movie: testMovie(1),
        isFavorite: true,
      );

      expect(failureOf(result), isA<CacheFailure>());
    });
  });

  group('watchFavorites', () {
    test('emits the current list and then every change', () async {
      final emitted = <List<int>>[];
      final subscription = repo.watchFavorites().listen(
        (movies) => emitted.add([for (final m in movies) m.id]),
      );
      await pumpEventQueue();

      await repo.toggleFavoriteMovie(movie: testMovie(1), isFavorite: true);
      await pumpEventQueue();

      expect(emitted, [
        <int>[],
        [1],
      ]);
      await subscription.cancel();
    });
  });

  group('syncFavorites', () {
    test('sends the queued change, then refreshes from TMDB', () async {
      await repo.toggleFavoriteMovie(movie: testMovie(1), isFavorite: true);

      expectSuccess(await repo.syncFavorites());

      expect(adapter.calls, [
        'POST account/$testAccountId/favorite',
        'GET account/$testAccountId/favorite/movies',
      ]);
      expect(server.posted.single, {
        'media_type': 'movie',
        'media_id': 1,
        'favorite': true,
      });
      expect(server.remoteIds, [1]);
      expect(local.readPending(), isEmpty);
      expect(localIds(), {1});
    });

    test('with pull: false it only sends the queue', () async {
      await repo.toggleFavoriteMovie(movie: testMovie(1), isFavorite: true);

      expectSuccess(await repo.syncFavorites(pull: false));

      expect(adapter.calls, ['POST account/$testAccountId/favorite']);
    });

    test(
      'keeps the queue while offline and sends it when back online',
      () async {
        server.online = false;
        await repo.toggleFavoriteMovie(movie: testMovie(5), isFavorite: true);

        final offline = await repo.syncFavorites();

        expect(failureOf(offline), isA<NetworkFailure>());
        expect(local.readPending(), {5: true});
        expect(localIds(), {5}); // the user still sees the favorite

        server.online = true;
        expectSuccess(await repo.syncFavorites());

        expect(server.remoteIds, [5]);
        expect(local.readPending(), isEmpty);
        expect(localIds(), {5});
      },
    );

    group('errors that can be retried keep the change in the queue', () {
      final cases = <int, Matcher>{
        401: isA<UnauthorizedFailure>(),
        408: isA<ServerFailure>(),
        429: isA<RateLimitFailure>(),
        500: isA<ServerFailure>(),
      };
      cases.forEach((status, matcher) {
        test('HTTP $status', () async {
          await repo.toggleFavoriteMovie(movie: testMovie(1), isFavorite: true);
          server.postStatus = status;

          final result = await repo.syncFavorites();

          expect(failureOf(result), matcher);
          expect(local.readPending(), {1: true});
          // The sync stopped: no refresh that could overwrite the queue.
          expect(adapter.calls, ['POST account/$testAccountId/favorite']);
        });
      });
    });

    group('errors that can never succeed drop the change', () {
      for (final status in [404, 422]) {
        test('HTTP $status', () async {
          await repo.toggleFavoriteMovie(movie: testMovie(7), isFavorite: true);
          server.postStatus = status;

          final result = await repo.syncFavorites();

          expectSuccess(result);
          expect(local.readPending(), isEmpty);
          // The refresh ran and TMDB (which never got the change) won.
          expect(localIds(), isEmpty);
        });
      }
    });

    test('TMDB is the truth for everything that is not queued', () async {
      await local.writeFavorites([AccountMovieDto.fromMovie(testMovie(4))]);
      server.remoteIds = [1];

      expectSuccess(await repo.syncFavorites());

      expect(localIds(), {1}); // stale movie 4 is gone
    });

    test('reads every page of the remote list', () async {
      server.pageSize = 2;
      server.remoteIds = [1, 2, 3, 4, 5];

      expectSuccess(await repo.syncFavorites());

      expect(localIds(), {1, 2, 3, 4, 5});
      expect(getRequests(), 3);
    });

    test('a favorite added while the refresh is running is not lost', () async {
      server.remoteIds = [1];
      server.duringGetFavorites = () async {
        // The user taps the heart while the request is on its way.
        await repo.toggleFavoriteMovie(movie: testMovie(9), isFavorite: true);
      };

      expectSuccess(await repo.syncFavorites());

      expect(localIds(), {1, 9});
      expect(local.readPending(), {9: true});
    });

    test(
      'a favorite removed while the refresh is running stays removed',
      () async {
        server.remoteIds = [3];
        await repo.toggleFavoriteMovie(movie: testMovie(2), isFavorite: true);
        expectSuccess(await repo.syncFavorites());
        expect(localIds(), {2, 3});

        server.duringGetFavorites = () async {
          await repo.toggleFavoriteMovie(
            movie: testMovie(2),
            isFavorite: false,
          );
        };
        expectSuccess(await repo.syncFavorites());

        // TMDB still lists movie 2, but the queued removal wins.
        expect(localIds(), {3});
        expect(local.readPending(), {2: false});
      },
    );

    test('concurrent calls share one run and never overlap', () async {
      server.remoteIds = [1];

      final first = repo.syncFavorites();
      final second = repo.syncFavorites();

      expect(second, same(first));
      expectSuccess(await first);
      expect(server.maxInFlight, 1);
      // The second call asked for a refresh too: the run repeats once.
      expect(getRequests(), 2);
    });
  });
}
