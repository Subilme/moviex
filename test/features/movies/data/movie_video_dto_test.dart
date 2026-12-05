import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/movies/data/models/movie_video_dto.dart';
import 'package:moviex/features/movies/domain/entities/movie_video.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('MovieVideoDto -> MovieVideo', () {
    test('maps all fields', () {
      final video = MovieVideoDto.fromJson(videoJson('a')).toMovieVideo();

      expect(video.id, 'a');
      expect(video.name, 'Video a');
      expect(video.key, 'key-a');
      expect(video.site, VideoSite.youtube);
      expect(video.type, VideoType.trailer);
      expect(video.size, 1080);
      expect(video.official, isTrue);
      expect(video.publishedAt, DateTime.utc(2024, 3, 1, 12));
    });

    test('a missing site or type becomes unknown', () {
      final video = MovieVideoDto.fromJson(
        videoJson('a', site: null, type: null),
      ).toMovieVideo();

      expect(video.site, VideoSite.unknown);
      expect(video.type, VideoType.unknown);
    });

    test('a site or type the app does not know becomes unknown', () {
      final video = MovieVideoDto.fromJson(
        videoJson('a', site: 'Vimeo', type: 'Interview'),
      ).toMovieVideo();

      expect(video.site, VideoSite.unknown);
      expect(video.type, VideoType.unknown);
    });
  });
}
