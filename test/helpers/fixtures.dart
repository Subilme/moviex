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

/// JSON of one cast member inside `credits.cast`.
Map<String, dynamic> castJson(
  int id, {
  String character = 'Hero',
  int? gender = 1,
}) => {
  'adult': false,
  'gender': gender,
  'known_for_department': 'Acting',
  'id': id,
  'name': 'Actor $id',
  'original_name': 'Actor $id',
  'popularity': 5.5,
  'profile_path': '/actor$id.jpg',
  'cast_id': 100 + id,
  'character': character,
  'credit_id': 'cast-credit-$id',
  'order': id,
};

/// JSON of one crew entry inside `credits.crew`. The same person appears once
/// per job in TMDB, so the same [id] can be used with different [job]s.
Map<String, dynamic> crewJson(int id, String job, {int? gender = 2}) => {
  'adult': false,
  'gender': gender,
  'id': id,
  'name': 'Crew $id',
  'original_name': 'Crew $id',
  'popularity': 1.5,
  'profile_path': null,
  'credit_id': 'crew-credit-$id-$job',
  'department': 'Directing',
  'job': job,
};

/// JSON of one video inside `videos.results`.
Map<String, dynamic> videoJson(
  String id, {
  String? site = 'YouTube',
  String? type = 'Trailer',
  bool official = true,
}) => {
  'name': 'Video $id',
  'key': 'key-$id',
  'site': site,
  'size': 1080,
  'type': type,
  'official': official,
  'published_at': '2024-03-01T12:00:00.000Z',
  'id': id,
};
