import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/api_client.dart';
import 'package:moviex/core/providers/providers.dart' show talkerProvider;
import 'package:moviex/core/providers/tmdb_credentials.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../helpers/fake_dio_adapter.dart';

/// Unlike the other tests, this one uses the REAL [apiClientProvider]:
/// only the network adapter is replaced, so the real interceptors run.
void main() {
  late FakeHttpClientAdapter adapter;

  ProviderContainer makeRealApiContainer() {
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        tmdbCredentialsProvider.overrideWithValue(
          const TmdbCredentials(
            apiKey: 'my-key',
            accessToken: 'my-token',
            accountId: 1,
          ),
        ),
        talkerProvider.overrideWithValue(
          Talker(settings: TalkerSettings(enabled: false)),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    adapter = FakeHttpClientAdapter((options) async => jsonResponse({}));
  });

  group('apiClientProvider', () {
    test('points at the TMDB v3 API with 30 second timeouts', () {
      final dio = makeRealApiContainer().read(apiClientProvider);

      expect(dio.options.baseUrl, 'https://api.themoviedb.org/3/');
      expect(dio.options.connectTimeout, const Duration(seconds: 30));
      expect(dio.options.receiveTimeout, const Duration(seconds: 30));
    });

    test('adds the api key and the bearer token to every request', () async {
      final dio = makeRealApiContainer().read(apiClientProvider);
      dio.httpClientAdapter = adapter;

      await dio.get<dynamic>('movie/popular');

      final request = adapter.requests.single;
      expect(request.queryParameters['api_key'], 'my-key');
      expect(request.headers['Authorization'], 'Bearer my-token');
    });

    test('keeps the query parameters of the caller', () async {
      final dio = makeRealApiContainer().read(apiClientProvider);
      dio.httpClientAdapter = adapter;

      await dio.get<dynamic>('movie/popular', queryParameters: {'page': 3});

      final query = adapter.requests.single.queryParameters;
      expect(query['page'], 3);
      expect(query['api_key'], 'my-key');
    });
  });
}
