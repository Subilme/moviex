import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/movies/domain/entities/movie_video.dart';

void main() {
  group('VideoSite.fromJson', () {
    test('knows YouTube in any letter case', () {
      expect(VideoSite.fromJson('YouTube'), VideoSite.youtube);
      expect(VideoSite.fromJson('youtube'), VideoSite.youtube);
    });

    test('anything else is unknown', () {
      expect(VideoSite.fromJson('Vimeo'), VideoSite.unknown);
      expect(VideoSite.fromJson(''), VideoSite.unknown);
    });
  });

  group('VideoType.fromJson', () {
    final cases = <String, VideoType>{
      'Trailer': VideoType.trailer,
      'Teaser': VideoType.teaser,
      'Clip': VideoType.clip,
      'Featurette': VideoType.featurette,
      'Behind the Scenes': VideoType.behindTheScenes,
      'Bloopers': VideoType.bloopers,
      'Opening Credits': VideoType.openingCredits,
    };
    cases.forEach((text, type) {
      test('"$text" -> $type', () {
        expect(VideoType.fromJson(text), type);
      });
    });

    test('an unexpected value is unknown', () {
      expect(VideoType.fromJson('Interview'), VideoType.unknown);
    });
  });

  group('MovieVideo.videoUri', () {
    MovieVideo videoOn(VideoSite site) => MovieVideo(
      name: 'n',
      key: 'abc123',
      site: site,
      size: 1080,
      type: VideoType.trailer,
      official: true,
      publishedAt: DateTime.utc(2024),
      id: 'id',
    );

    test('a YouTube video links to the watch page', () {
      expect(
        videoOn(VideoSite.youtube).videoUri,
        Uri.parse('https://www.youtube.com/watch?v=abc123'),
      );
    });

    test('a video of an unknown site has no link', () {
      expect(videoOn(VideoSite.unknown).videoUri, isNull);
    });
  });
}
