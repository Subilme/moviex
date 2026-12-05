import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/movies/data/models/movie_list_dto.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('MovieListDto -> MoviePage', () {
    test('maps the movies and the paging fields', () {
      final page = MovieListDto.fromJson(
        moviePageJson(page: 2, totalPages: 5, ids: [10, 11]),
      ).toMoviePage();

      expect([for (final m in page.movies) m.id], [10, 11]);
      expect(page.page, 2);
      expect(page.totalPages, 5);
      expect(page.totalResults, 10);
    });

    test('an empty results list is a valid page', () {
      final page = MovieListDto.fromJson(moviePageJson()).toMoviePage();

      expect(page.movies, isEmpty);
    });

    test('a response without paging fields throws', () {
      expect(
        () => MovieListDto.fromJson({'results': <Object>[]}),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
