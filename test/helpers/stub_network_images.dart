import 'dart:async';
import 'dart:io';

import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';

/// An HTTP request whose answer never arrives.
class _NeverRespondingRequest implements HttpClientRequest {
  @override
  Future<HttpClientResponse> close() => Completer<HttpClientResponse>().future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NeverRespondingClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _NeverRespondingRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Like `testWidgets`, but `Image.network` neither downloads anything nor
/// fails: the picture simply stays "loading" for the whole test.
///
/// Why: in tests every download fails (flutter_test answers HTTP 400), and
/// a failed image shows its `errorBuilder` on the next frame. A widget whose
/// error view is not meant for the layout it sits in would then break every
/// test that pumps twice. With this wrapper the avatar is out of the picture.
///
/// The override is reset in `finally`: Flutter checks at the end of the test
/// that nobody left it set.
void testWidgetsWithStubbedImages(
  String description,
  WidgetTesterCallback callback,
) {
  testWidgets(description, (tester) async {
    debugNetworkImageHttpClientProvider = () => _NeverRespondingClient();
    try {
      await callback(tester);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  });
}
