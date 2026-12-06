import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviex/features/movies/presentation/movie_detail/widgets/movie_detail_header.dart';

import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';
import '../../../../../helpers/stub_network_images.dart';

void main() {
  late int backTaps;
  late int bookmarkTaps;

  setUp(() {
    backTaps = 0;
    bookmarkTaps = 0;
  });

  Future<void> pumpHeader(WidgetTester tester, {String? backdropPath}) =>
      pumpApp(
        tester,
        MovieDetailHeader(
          movie: testMovie(1).copyWith(backdropPath: backdropPath),
          onTapBack: () => backTaps++,
          onTapBookmark: () => bookmarkTaps++,
        ),
      );

  group('MovieDetailHeader', () {
    testWidgetsWithStubbedImages('the back button calls onTapBack', (
      tester,
    ) async {
      await pumpHeader(tester);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();

      expect(backTaps, 1);
      expect(bookmarkTaps, 0);
    });

    testWidgetsWithStubbedImages('the bookmark button calls onTapBookmark', (
      tester,
    ) async {
      await pumpHeader(tester);

      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pump();

      expect(bookmarkTaps, 1);
      expect(backTaps, 0);
    });

    testWidgetsWithStubbedImages(
      'without a backdrop there is no network image',
      (tester) async {
        await pumpHeader(tester);

        expect(find.byType(Image), findsNothing);
      },
    );

    testWidgetsWithStubbedImages('an empty backdrop path is treated as none', (
      tester,
    ) async {
      await pumpHeader(tester, backdropPath: '');

      expect(find.byType(Image), findsNothing);
    });

    testWidgetsWithStubbedImages(
      'with a backdrop it loads the TMDB w780 image',
      (tester) async {
        await pumpHeader(tester, backdropPath: '/backdrop.jpg');

        final image = tester.widget<Image>(find.byType(Image));
        expect(
          image.image,
          isA<NetworkImage>().having(
            (i) => i.url,
            'url',
            'https://image.tmdb.org/t/p/w780/backdrop.jpg',
          ),
        );
      },
    );

    testWidgetsWithStubbedImages('is 16:9', (tester) async {
      await pumpHeader(tester);

      final size = tester.getSize(find.byType(MovieDetailHeader));
      expect(size.width / size.height, closeTo(16 / 9, 0.01));
    });
  });
}
