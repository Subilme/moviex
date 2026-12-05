import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/movies/domain/entities/movie_page.dart';

MoviePage pageOf(int page, int totalPages) => MoviePage(
  movies: const [],
  page: page,
  totalPages: totalPages,
  totalResults: 0,
);

void main() {
  group('MoviePage.hasMore', () {
    test('is true while there are pages left', () {
      expect(pageOf(1, 3).hasMore, isTrue);
      expect(pageOf(2, 3).hasMore, isTrue);
    });

    test('is false on the last page', () {
      expect(pageOf(3, 3).hasMore, isFalse);
    });

    test('is false if TMDB reports no pages at all', () {
      expect(pageOf(1, 0).hasMore, isFalse);
    });
  });
}
