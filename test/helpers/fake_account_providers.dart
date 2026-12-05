import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:moviex/features/account/domain/entities/rated_movie.dart';
import 'package:moviex/features/account/domain/entities/user.dart';
import 'package:moviex/features/account/domain/usecases/get_rated_movies_usecase.dart';
import 'package:moviex/features/account/presentation/providers/user_provider.dart';

User testUser({
  String? name = 'Alice',
  String? description,
  String? avatarUrl,
  String? language,
  String? country,
}) => User(
  id: 1,
  username: 'alice',
  name: name,
  description: description,
  avatarUrl: avatarUrl,
  language: language,
  country: country,
);

/// A user notifier that shows what the test gives it and counts refreshes.
class FakeUserNotifier extends UserNotifier {
  FakeUserNotifier(this._user);

  final Future<User> _user;

  /// How many times the UI asked for a refresh.
  int refreshes = 0;

  @override
  FutureOr<User> build() => _user;

  @override
  Future<void> refresh() async => refreshes++;
}

/// Controls what the profile screen gets for the user and for the rated
/// movies. Until the test calls one of the `complete`/`fail` methods the
/// matching data is "loading".
class AccountHarness {
  // `late final`: created on first use, which is INSIDE the test. A Completer
  // created in `setUp` lives outside the zone in which `testWidgets` runs, and
  // its results are delivered in a microtask that `tester.pump()` never runs.
  late final _user = Completer<User>()..future.ignore();
  late final _rated = Completer<List<RatedMovie>>()..future.ignore();

  late final FakeUserNotifier userNotifier = FakeUserNotifier(_user.future);

  /// How many times `ratedProvider` was built (it is built again after
  /// `ref.invalidate(ratedProvider)`).
  int ratedBuilds = 0;

  /// Pass these to `pumpApp(overrides: [...])`.
  List<Override> get overrides => [
    userNotifierProvider.overrideWith(() => userNotifier),
    ratedProvider.overrideWith((ref) {
      ratedBuilds++;
      return _rated.future;
    }),
  ];

  void completeUser(User user) => _user.complete(user);
  void failUser(Object error) => _user.completeError(error);
  void completeRated(List<RatedMovie> rated) => _rated.complete(rated);
  void failRated(Object error) => _rated.completeError(error);
}
