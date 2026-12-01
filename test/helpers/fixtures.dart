import 'package:moviex/features/movies/domain/entities/movie.dart';

/// JSON of one movie as TMDB sends it (snake_case keys).
Map<String, dynamic> movieJson(int id, {String? title}) => {
  'id': id,
  'title': title ?? 'Movie $id',
  'original_title': title ?? 'Movie $id',
  'original_language': 'en',
  'adult': false,
  'video': false,
  'genre_ids': [18],
  'overview': 'Overview of movie $id',
  'popularity': 12.5,
  'vote_average': 7.5,
  'vote_count': 100,
  'poster_path': '/poster$id.jpg',
  'release_date': '2024-01-01',
};

/// JSON of one page of a movie list (popular, trending, favorites...).
Map<String, dynamic> moviePageJson({
  int page = 1,
  int totalPages = 1,
  List<int> ids = const [],
}) => {
  'page': page,
  'results': [for (final id in ids) movieJson(id)],
  'total_pages': totalPages,
  'total_results': ids.length * totalPages,
};

/// A domain [Movie] with only the required fields.
Movie testMovie(int id) => Movie(
  id: id,
  originalLanguage: 'en',
  originalTitle: 'Movie $id',
  title: 'Movie $id',
);
