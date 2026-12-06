import 'dart:async';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/presentation/movie_detail/providers/movie_detail_provider.dart';

import 'future_harness.dart';

/// A movie detail notifier that shows what the test gives it and counts
/// refreshes.
class FakeMovieDetailNotifier extends MovieDetailNotifier {
  FakeMovieDetailNotifier(super.movieId, this._movie);

  final Future<Movie> _movie;

  /// How many times the UI asked for a refresh.
  int refreshes = 0;

  @override
  FutureOr<Movie> build() => _movie;

  @override
  Future<void> refresh() async => refreshes++;
}

/// Controls the movie shown by the details screen. Until the test calls
/// [complete] or [fail] the screen is "loading".
class MovieDetailHarness {
  final _movie = FutureHarness<Movie>();

  /// The notifier created for the screen (set when the screen asks for it).
  FakeMovieDetailNotifier? notifier;

  /// Pass this to `pumpApp(overrides: [...])`.
  Override get override => movieDetailNotifierProvider.overrideWith2(
    (movieId) => notifier = FakeMovieDetailNotifier(movieId, _movie.future),
  );

  void complete(Movie movie) => _movie.complete(movie);

  void fail(Object error) => _movie.fail(error);
}
