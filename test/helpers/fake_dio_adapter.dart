import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Decides how the fake "server" answers one request.
typedef FakeApiHandler = Future<ResponseBody> Function(RequestOptions options);

/// Replaces the real network layer of [Dio].
///
/// Everything above it (data sources, repositories, mappers, error handling)
/// stays real. This is the Dio equivalent of `MockClient` in the lichess tests.
class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this._handler);

  final FakeApiHandler _handler;

  /// Every request that reached the "network", in order.
  final List<RequestOptions> requests = [];

  /// Short labels like `GET movie/popular`: handy for asserting call order.
  List<String> get calls => [for (final r in requests) '${r.method} ${r.path}'];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

/// A [Dio] without base URL or interceptors: requests go to [adapter].
/// Paths stay exactly as the data sources wrote them (`movie/popular`).
Dio makeTestDio(FakeHttpClientAdapter adapter) {
  return Dio()..httpClientAdapter = adapter;
}

/// A successful (by default) JSON response.
ResponseBody jsonResponse(Object body, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

/// An error response with an empty body. Dio turns any status >= 400 into a
/// `DioException` of type `badResponse`, exactly as with the real network.
ResponseBody statusResponse(int status) => ResponseBody.fromString('', status);

/// Simulates "no internet": thrown by the adapter, Dio reports it as
/// `DioExceptionType.connectionError`.
Never throwConnectionError(RequestOptions options) {
  throw DioException(
    requestOptions: options,
    type: DioExceptionType.connectionError,
    message: 'No internet',
  );
}
