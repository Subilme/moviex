import 'dart:math' as math;

import 'package:dio/dio.dart';

import 'fake_dio_adapter.dart';
import 'fixtures.dart';
import 'test_container.dart';

/// A tiny stateful TMDB: it really stores the favorites it is sent, so a
/// test can check both what the app did and what the "server" ended up with.
class FakeFavoritesServer {
  List<int> remoteIds = [];
  int pageSize = 20;
  bool online = true;
  int postStatus = 200;

  /// The request bodies of every accepted POST.
  final List<Map<String, dynamic>> posted = [];

  /// Runs while a GET is "in flight" (after the answer is prepared, before it
  /// is delivered). Lets a test simulate the user acting mid-request.
  Future<void> Function()? duringGetFavorites;

  int _inFlight = 0;
  int maxInFlight = 0;

  Future<ResponseBody> handle(RequestOptions options) async {
    _inFlight++;
    maxInFlight = math.max(maxInFlight, _inFlight);
    try {
      if (!online) throwConnectionError(options);

      final call = '${options.method} ${options.path}';

      if (call == 'POST account/$testAccountId/favorite') {
        if (postStatus != 200) return statusResponse(postStatus);
        final body = Map<String, dynamic>.from(options.data as Map);
        posted.add(body);
        final id = body['media_id'] as int;
        if (body['favorite'] as bool) {
          if (!remoteIds.contains(id)) remoteIds.add(id);
        } else {
          remoteIds.remove(id);
        }
        return jsonResponse({'success': true, 'status_code': 1});
      }

      if (call == 'GET account/$testAccountId/favorite/movies') {
        await Future<void>.delayed(Duration.zero); // let other work interleave
        final page = options.queryParameters['page'] as int;
        final totalPages = math.max(1, (remoteIds.length / pageSize).ceil());
        final ids = remoteIds.skip((page - 1) * pageSize).take(pageSize);
        final response = jsonResponse(
          moviePageJson(page: page, totalPages: totalPages, ids: ids.toList()),
        );
        await duringGetFavorites?.call();
        return response;
      }

      return statusResponse(404);
    } finally {
      _inFlight--;
    }
  }
}
