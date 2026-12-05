import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/account/data/models/account_movie_dto.dart';
import 'package:moviex/features/account/data/models/account_movie_list_dto.dart';
import 'package:moviex/features/movies/domain/entities/genre.dart';

import '../../../helpers/account_fixtures.dart';
import '../../../helpers/fixtures.dart';

void main() {
  group('AccountMovieDto', () {
    test('reads the rating together with the movie fields', () {
      final dto = AccountMovieDto.fromJson(accountMovieJson(7, rating: 8.5));

      expect(dto.id, 7);
      expect(dto.title, 'Movie 7');
      expect(dto.rating, 8.5);
      expect(dto.genreIds, [18]);
    });

    test('a movie without a rating gets 0', () {
      final dto = AccountMovieDto.fromJson(movieJson(1));

      expect(dto.rating, 0.0);
    });

    test('toMovie keeps the movie fields', () {
      final movie = AccountMovieDto.fromJson(accountMovieJson(7)).toMovie();

      expect(movie.id, 7);
      expect(movie.title, 'Movie 7');
      expect(movie.posterPath, '/poster7.jpg');
      expect(movie.voteAverage, 7.5);
      expect(movie.genreIds, [18]);
    });

    test('toRatedMovie combines the movie and the rating', () {
      final rated = AccountMovieDto.fromJson(
        accountMovieJson(7, rating: 9),
      ).toRatedMovie();

      expect(rated.movie.id, 7);
      expect(rated.rating, 9.0);
    });

    test('toJson and fromJson give the same movie back', () {
      final original = AccountMovieDto.fromJson(accountMovieJson(7, rating: 8));

      final copy = AccountMovieDto.fromJson(original.toJson());

      expect(copy.id, original.id);
      expect(copy.title, original.title);
      expect(copy.genreIds, original.genreIds);
      expect(copy.voteAverage, original.voteAverage);
      expect(copy.posterPath, original.posterPath);
      expect(copy.rating, original.rating);
    });
  });

  group('AccountMovieDto.fromMovie', () {
    test('copies the movie fields', () {
      final dto = AccountMovieDto.fromMovie(
        testMovie(5).copyWith(
          posterPath: '/p.jpg',
          voteAverage: 6.5,
          releaseDate: '2024-02-02',
          genreIds: [18],
        ),
      );

      expect(dto.id, 5);
      expect(dto.title, 'Movie 5');
      expect(dto.posterPath, '/p.jpg');
      expect(dto.voteAverage, 6.5);
      expect(dto.releaseDate, '2024-02-02');
    });

    test('genre ids win when the movie has them', () {
      final dto = AccountMovieDto.fromMovie(
        testMovie(1).copyWith(
          genreIds: [1, 2],
          genres: [const Genre(id: 99, name: 'Other')],
        ),
      );

      expect(dto.genreIds, [1, 2]);
    });

    test('genre ids are taken from genres on the details screen', () {
      // The details screen fills `genres` but leaves `genreIds` empty.
      final dto = AccountMovieDto.fromMovie(
        testMovie(1).copyWith(
          genres: [
            const Genre(id: 18, name: 'Drama'),
            const Genre(id: 53, name: 'Thriller'),
          ],
        ),
      );

      expect(dto.genreIds, [18, 53]);
    });
  });

  group('AccountMovieListDto', () {
    test('reads the page and its movies', () {
      final list = AccountMovieListDto.fromJson(
        accountPageJson(page: 2, totalPages: 4, ratedById: {1: 7.0, 2: 9.0}),
      );

      expect(list.page, 2);
      expect(list.totalPages, 4);
      expect([for (final m in list.results) m.id], [1, 2]);
      expect([for (final m in list.results) m.rating], [7.0, 9.0]);
    });
  });
}
