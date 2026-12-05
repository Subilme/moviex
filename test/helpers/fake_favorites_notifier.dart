import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/account/presentation/providers/favorites_notifier.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';

/// A favorites notifier that talks to nobody: it shows whatever the test
/// puts into [source] and only records what the UI asks it to do.
///
/// This is how widgets are tested here: the screen is real, the data behind
/// it is under the test's control. (The real notifier is tested separately,
/// with a fake network and a real Hive box.)
class FakeFavoritesNotifier extends FavoritesNotifier {
  FakeFavoritesNotifier(this.source);

  final Stream<Map<int, Movie>> source;

  /// Movies the UI asked to toggle, in order.
  final List<Movie> toggled = [];

  /// How many times the UI asked for a refresh.
  int refreshes = 0;

  @override
  Stream<Map<int, Movie>> build() => source;

  @override
  Future<void> toggle(Movie movie) async => toggled.add(movie);

  @override
  Future<void> refresh() async => refreshes++;
}

/// Owns the stream behind a [FakeFavoritesNotifier].
///
/// Until the test calls [emit] or [emitError] the favorites are "loading".
class FavoritesHarness {
  FavoritesHarness() {
    // A controller nobody listened to never finishes closing: do not await it.
    addTearDown(() => unawaited(_controller.close()));
  }

  final _controller = StreamController<Map<int, Movie>>();

  late final FakeFavoritesNotifier notifier = FakeFavoritesNotifier(
    _controller.stream,
  );

  /// Pass this to `pumpApp(overrides: [...])`.
  Override get override =>
      favoritesNotifierProvider.overrideWith(() => notifier);

  /// The favorites become exactly [movies]. Call `tester.pump()` afterwards.
  void emit(List<Movie> movies) {
    _controller.add({for (final m in movies) m.id: m});
  }

  /// The favorites fail to load. Call `tester.pump()` afterwards.
  void emitError(Object error) => _controller.addError(error);
}
