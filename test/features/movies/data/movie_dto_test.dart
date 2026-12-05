import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/movies/data/models/movie_dto.dart';
import 'package:moviex/features/movies/domain/entities/gender.dart';
import 'package:moviex/features/movies/domain/entities/genre.dart';
import 'package:moviex/features/movies/domain/entities/movie_video.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('MovieDto -> Movie', () {
    test('maps every field of a full TMDB response', () {
      final movie = MovieDto.fromJson({
        ...movieJson(550, title: 'Fight Club'),
        'backdrop_path': '/backdrop.jpg',
        'budget': 63000000,
        'revenue': 100853753,
        'runtime': 139,
        'genres': [
          {'id': 18, 'name': 'Drama'},
        ],
      }).toMovie();

      expect(movie.id, 550);
      expect(movie.title, 'Fight Club');
      expect(movie.originalTitle, 'Fight Club');
      expect(movie.originalLanguage, 'en');
      expect(movie.overview, 'Overview of movie 550');
      expect(movie.posterPath, '/poster550.jpg');
      expect(movie.backdropPath, '/backdrop.jpg');
      expect(movie.releaseDate, '2024-01-01');
      expect(movie.budget, 63000000);
      expect(movie.revenue, 100853753);
      expect(movie.runtime, 139);
      expect(movie.popularity, 12.5);
      expect(movie.voteAverage, 7.5);
      expect(movie.voteCount, 100);
      expect(movie.genreIds, [18]);
      expect(movie.genres, [const Genre(id: 18, name: 'Drama')]);
      expect(movie.adult, isFalse);
      expect(movie.video, isFalse);
    });

    test('a minimal response gets safe defaults', () {
      final movie = MovieDto.fromJson({
        'id': 1,
        'title': 'T',
        'original_title': 'T',
        'original_language': 'en',
      }).toMovie();

      expect(movie.overview, isNull);
      expect(movie.posterPath, isNull);
      expect(movie.releaseDate, isNull);
      expect(movie.budget, 0);
      expect(movie.runtime, 0);
      expect(movie.voteAverage, 0.0);
      expect(movie.genres, isEmpty);
      expect(movie.videos, isEmpty);
      expect(movie.cast, isEmpty);
      expect(movie.crew, isEmpty);
    });

    test('integers are accepted where doubles are expected', () {
      final movie = MovieDto.fromJson({
        ...movieJson(1),
        'popularity': 10,
        'vote_average': 8,
      }).toMovie();

      expect(movie.popularity, 10.0);
      expect(movie.voteAverage, 8.0);
    });

    test('a missing required field throws', () {
      expect(
        () => MovieDto.fromJson({'id': 1, 'original_title': 'T'}),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('videos', () {
    test('the {"results": [...]} wrapper of TMDB is flattened', () {
      final movie = MovieDto.fromJson({
        ...movieJson(1),
        'videos': {
          'results': [
            videoJson('a'),
            videoJson('b', type: 'Teaser'),
          ],
        },
      }).toMovie();

      expect([for (final v in movie.videos) v.id], ['a', 'b']);
      expect(movie.videos.first.type, VideoType.trailer);
      expect(movie.videos.last.type, VideoType.teaser);
    });
  });

  group('credits', () {
    test('cast keeps the order of TMDB and maps the gender', () {
      final movie = MovieDto.fromJson({
        ...movieJson(1),
        'credits': {
          'cast': [
            castJson(2, character: 'Villain', gender: 2),
            castJson(1, character: 'Hero', gender: 1),
            castJson(3, character: 'Extra', gender: null),
          ],
          'crew': <Object>[],
        },
      }).toMovie();

      expect([for (final c in movie.cast) c.id], [2, 1, 3]);
      expect(movie.cast.first.character, 'Villain');
      expect(movie.cast.first.department, 'Acting');
      expect(
        [for (final c in movie.cast) c.gender],
        [Gender.male, Gender.female, Gender.unknown],
      );
    });

    test('a person with several jobs becomes one crew member', () {
      final movie = MovieDto.fromJson({
        ...movieJson(1),
        'credits': {
          'cast': <Object>[],
          'crew': [
            crewJson(1, 'Director'),
            crewJson(2, 'Producer'),
            crewJson(1, 'Writer'),
          ],
        },
      }).toMovie();

      expect([for (final c in movie.crew) c.id], [1, 2]);
      expect(movie.crew.first.jobs, ['Director', 'Writer']);
      expect(movie.crew.last.jobs, ['Producer']);
    });

    test('the same job listed twice is kept once', () {
      final movie = MovieDto.fromJson({
        ...movieJson(1),
        'credits': {
          'cast': <Object>[],
          'crew': [crewJson(1, 'Director'), crewJson(1, 'Director')],
        },
      }).toMovie();

      expect(movie.crew.single.jobs, ['Director']);
    });

    test('credits without cast and crew map to empty lists', () {
      final movie = MovieDto.fromJson({
        ...movieJson(1),
        'credits': <String, dynamic>{},
      }).toMovie();

      expect(movie.cast, isEmpty);
      expect(movie.crew, isEmpty);
    });
  });
}
