import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/domain/entities/movie_video.dart';

import '../../../helpers/fixtures.dart';

MovieVideo video(
  String id, {
  VideoType type = VideoType.trailer,
  VideoSite site = VideoSite.youtube,
  bool official = true,
}) => MovieVideo(
  name: 'Video $id',
  key: 'key-$id',
  site: site,
  size: 1080,
  type: type,
  official: official,
  publishedAt: DateTime.utc(2024),
  id: id,
);

Movie movieWith(List<MovieVideo> videos) =>
    testMovie(1).copyWith(videos: videos);

void main() {
  group('Movie.trailer', () {
    test('is null when there are no videos', () {
      expect(movieWith([]).trailer, isNull);
    });

    test('ignores videos that are not trailers', () {
      final movie = movieWith([
        video('a', type: VideoType.teaser),
        video('b', type: VideoType.clip),
      ]);

      expect(movie.trailer, isNull);
    });

    test('ignores trailers that are not on YouTube', () {
      final movie = movieWith([video('a', site: VideoSite.unknown)]);

      expect(movie.trailer, isNull);
    });

    test('picks the trailer among other videos', () {
      final movie = movieWith([
        video('teaser', type: VideoType.teaser),
        video('trailer'),
      ]);

      expect(movie.trailer?.id, 'trailer');
    });

    test('prefers an official trailer even if it comes later', () {
      final movie = movieWith([
        video('fan', official: false),
        video('official'),
      ]);

      expect(movie.trailer?.id, 'official');
    });

    test('falls back to the first trailer when none is official', () {
      final movie = movieWith([
        video('first', official: false),
        video('second', official: false),
      ]);

      expect(movie.trailer?.id, 'first');
    });
  });
}
