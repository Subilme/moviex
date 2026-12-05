import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:moviex/features/account/data/datasources/favorite_local_data_source.dart';
import 'package:moviex/features/account/data/models/account_movie_dto.dart';

import '../../../helpers/account_fixtures.dart';
import '../../../helpers/fixtures.dart';
import '../../../helpers/test_container.dart';
import '../../../helpers/wait_until.dart';

// The keys under which the data source stores things. If someone renames
// them, existing users lose their saved favorites: these tests make it loud.
const moviesKey = 'movies';
const pendingKey = 'pending';

void main() {
  late Box<String> box;
  late FavoriteLocalDataSource local;

  setUp(() async {
    box = await openTestBox();
    local = FavoriteLocalDataSource(box);
  });

  List<int> ids(List<AccountMovieDto> movies) => [for (final m in movies) m.id];

  group('favorites', () {
    test('an empty box has no favorites', () {
      expect(local.readFavorites(), isEmpty);
    });

    test('what is written can be read back', () async {
      await local.writeFavorites([testAccountMovie(1), testAccountMovie(2)]);

      final read = local.readFavorites();

      expect(ids(read), [1, 2]);
      expect(read.first.title, 'Movie 1');
      expect(read.first.posterPath, '/poster1.jpg');
    });

    test('writing replaces the whole list', () async {
      await local.writeFavorites([testAccountMovie(1), testAccountMovie(2)]);
      await local.writeFavorites([testAccountMovie(3)]);

      expect(ids(local.readFavorites()), [3]);
    });

    test('a movie saved from the domain keeps its genres as ids', () async {
      final movie = testMovie(1).copyWith(genreIds: [18, 53]);
      await local.writeFavorites([AccountMovieDto.fromMovie(movie)]);

      expect(local.readFavorites().single.genreIds, [18, 53]);
    });

    test('damaged text is read as an empty list instead of crashing', () async {
      await box.put(moviesKey, 'this is not json');

      expect(local.readFavorites(), isEmpty);
    });

    test('valid JSON of the wrong shape is read as an empty list', () async {
      await box.put(moviesKey, '{"unexpected": true}');

      expect(local.readFavorites(), isEmpty);
    });
  });

  group('pending changes', () {
    test('an empty box has no pending changes', () {
      expect(local.readPending(), isEmpty);
    });

    test('what is written can be read back with int keys', () async {
      await local.writePending({1: true, 22: false});

      expect(local.readPending(), {1: true, 22: false});
    });

    test('damaged text is read as no pending changes', () async {
      await box.put(pendingKey, '[1, 2, 3]');

      expect(local.readPending(), isEmpty);
    });

    test('a key that is not a number is read as no pending changes', () async {
      await box.put(pendingKey, '{"abc": true}');

      expect(local.readPending(), isEmpty);
    });
  });

  group('watchFavorites', () {
    test('emits the current list at once', () async {
      await local.writeFavorites([testAccountMovie(1)]);

      final first = await local.watchFavorites().first;

      expect(ids(first), [1]);
    });

    test('emits again after every write', () async {
      final emitted = <List<int>>[];
      final subscription = local.watchFavorites().listen(
        (movies) => emitted.add(ids(movies)),
      );
      await waitUntil(() => emitted.length == 1, reason: 'the first emission');

      await local.writeFavorites([testAccountMovie(1)]);
      await local.writeFavorites([testAccountMovie(1), testAccountMovie(2)]);
      await waitUntil(() => emitted.length == 3, reason: 'two more emissions');

      expect(emitted, [
        <int>[],
        [1],
        [1, 2],
      ]);
      await subscription.cancel();
    });

    test('writing the pending queue does not emit', () async {
      final emitted = <List<int>>[];
      final subscription = local.watchFavorites().listen(
        (movies) => emitted.add(ids(movies)),
      );
      await waitUntil(() => emitted.length == 1, reason: 'the first emission');

      await local.writePending({1: true});
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(emitted, hasLength(1));
      await subscription.cancel();
    });

    test('stops emitting after the subscription is cancelled', () async {
      final emitted = <List<int>>[];
      final subscription = local.watchFavorites().listen(
        (movies) => emitted.add(ids(movies)),
      );
      await waitUntil(() => emitted.length == 1, reason: 'the first emission');
      await subscription.cancel();

      await local.writeFavorites([testAccountMovie(1)]);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(emitted, hasLength(1));
    });
  });
}
