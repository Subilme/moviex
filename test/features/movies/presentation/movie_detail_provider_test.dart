import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/presentation/movie_detail/providers/movie_detail_provider.dart';

import '../../../helpers/fake_dio_adapter.dart';
import '../../../helpers/fixtures.dart';
import '../../../helpers/test_container.dart';

/// Answers `movie/<id>` with a movie whose title is `Movie <id> v<n>`, where
/// `n` counts how many times this movie was requested. Set [status] to
/// something other than 200 to make every request fail.
class FakeDetailsServer {
  int status = 200;
  final Map<int, int> served = {};

  Future<ResponseBody> handle(RequestOptions options) async {
    final id = int.tryParse(options.path.replaceFirst('movie/', ''));
    if (id == null) return statusResponse(404);
    if (status != 200) return statusResponse(status);

    final version = served.update(id, (n) => n + 1, ifAbsent: () => 1);
    return jsonResponse({
      ...movieJson(id, title: 'Movie $id v$version'),
      'videos': {'results': <Object>[]},
    });
  }
}

void main() {
  late FakeDetailsServer server;
  late FakeHttpClientAdapter adapter;

  setUp(() {
    server = FakeDetailsServer();
    adapter = FakeHttpClientAdapter(server.handle);
  });

  Future<ProviderContainer> start() => makeContainer(dio: makeTestDio(adapter));

  group('movieDetailNotifierProvider', () {
    test('loads the details of the requested movie', () async {
      final container = await start();
      final provider = movieDetailNotifierProvider(550);
      container.listen(provider, (previous, next) {}); // autoDispose

      final movie = await container.read(provider.future);

      expect(movie.id, 550);
      expect(movie.title, 'Movie 550 v1');
      expect(adapter.calls, ['GET movie/550']);
    });

    test('every movie id has its own state', () async {
      final container = await start();
      final first = movieDetailNotifierProvider(1);
      final second = movieDetailNotifierProvider(2);
      container
        ..listen(first, (previous, next) {})
        ..listen(second, (previous, next) {});

      expect((await container.read(first.future)).title, 'Movie 1 v1');
      expect((await container.read(second.future)).title, 'Movie 2 v1');
    });

    test('an unknown movie surfaces as NotFoundFailure', () async {
      server.status = 404;
      final container = await start();
      final provider = movieDetailNotifierProvider(1);
      container.listen(provider, (previous, next) {});

      await expectLater(container.read(provider.future), throwsA(anything));

      expect(
        container.read(provider).error,
        isA<FailureException>().having(
          (e) => e.failure,
          'failure',
          isA<NotFoundFailure>(),
        ),
      );
    });

    test('refresh goes through loading and loads fresh data', () async {
      final container = await start();
      final provider = movieDetailNotifierProvider(1);
      final states = <AsyncValue<Movie>>[];
      container.listen(provider, (previous, next) => states.add(next));
      expect((await container.read(provider.future)).title, 'Movie 1 v1');

      await container.read(provider.notifier).refresh();

      expect(states.any((s) => s.isLoading), isTrue);
      expect(container.read(provider).requireValue.title, 'Movie 1 v2');
    });

    test('refresh recovers after a failed first load', () async {
      server.status = 500;
      final container = await start();
      final provider = movieDetailNotifierProvider(1);
      container.listen(provider, (previous, next) {});
      await expectLater(container.read(provider.future), throwsA(anything));

      server.status = 200;
      await container.read(provider.notifier).refresh();

      expect(container.read(provider).hasError, isFalse);
      expect(container.read(provider).requireValue.title, 'Movie 1 v1');
    });

    test('a failed refresh turns the state into an error', () async {
      final container = await start();
      final provider = movieDetailNotifierProvider(1);
      container.listen(provider, (previous, next) {});
      await container.read(provider.future);

      server.status = 500;
      await container.read(provider.notifier).refresh();

      expect(
        container.read(provider).error,
        isA<FailureException>().having(
          (e) => e.failure,
          'failure',
          isA<ServerFailure>(),
        ),
      );
    });
  });
}
