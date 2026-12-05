import 'package:moviex/features/account/data/models/account_movie_dto.dart';

import 'fixtures.dart';

/// JSON of `GET account/{id}` as TMDB sends it.
Map<String, dynamic> userJson({
  int id = 1,
  String username = 'alice',
  String? name = 'Alice',
}) => {
  'id': id,
  'name': name,
  'username': username,
  'description': 'Hello there',
  'avatar': {
    'gravatar': {'hash': 'abc123'},
    'tmdb': {'avatar_path': '/avatar.jpg'},
  },
  'iso_639_1': 'en',
  'regional_settings': {'language': 'ru', 'country': 'RU'},
};

/// JSON of a movie from the favorites or rated lists: a movie plus `rating`.
Map<String, dynamic> accountMovieJson(int id, {double rating = 0}) => {
  ...movieJson(id),
  'rating': rating,
};

/// JSON of one page of `account/{id}/favorite/movies` or `.../rated/movies`.
Map<String, dynamic> accountPageJson({
  int page = 1,
  int totalPages = 1,
  Map<int, double> ratedById = const {},
}) => {
  'page': page,
  'results': [
    for (final entry in ratedById.entries)
      accountMovieJson(entry.key, rating: entry.value),
  ],
  'total_pages': totalPages,
  'total_results': ratedById.length * totalPages,
};

/// A DTO for tests that need one without going through JSON.
AccountMovieDto testAccountMovie(int id) =>
    AccountMovieDto.fromJson(accountMovieJson(id));
