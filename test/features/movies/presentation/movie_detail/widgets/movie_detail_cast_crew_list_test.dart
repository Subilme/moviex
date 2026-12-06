import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/movies/domain/entities/cast_member.dart';
import 'package:moviex/features/movies/domain/entities/crew_member.dart';
import 'package:moviex/features/movies/domain/entities/movie.dart';
import 'package:moviex/features/movies/presentation/movie_detail/widgets/movie_detail_cast_crew_list.dart';

import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';
import '../../../../../helpers/screen_size.dart';
import '../../../../../helpers/stub_network_images.dart';

CastMember cast(int id) => CastMember(
  department: 'Acting',
  id: id,
  name: 'Actor $id',
  originalName: 'Actor $id',
  castId: 100 + id,
  character: 'Role $id',
  creditId: 'cast-$id',
);

CrewMember crew(int id) => CrewMember(
  id: id,
  name: 'Crew $id',
  originalName: 'Crew $id',
  creditId: 'crew-$id',
  department: 'Directing',
  jobs: const ['Director', 'Writer'],
);

Future<void> pumpList(
  WidgetTester tester, {
  List<CastMember> cast = const [],
  List<CrewMember> crew = const [],
}) {
  // A wide screen, so that the lazy horizontal lists build every card.
  useScreen(tester, width: 3000);
  final Movie movie = testMovie(1).copyWith(cast: cast, crew: crew);
  return pumpApp(tester, MovieDetailCastCrewList(movie: movie));
}

void main() {
  group('MovieDetailCastCrewList', () {
    testWidgetsWithStubbedImages('shows nothing without cast and crew', (
      tester,
    ) async {
      await pumpList(tester);

      expect(find.text('Cast'), findsNothing);
      expect(find.text('Crew'), findsNothing);
    });

    testWidgetsWithStubbedImages(
      'shows only the cast section when there is no crew',
      (tester) async {
        await pumpList(tester, cast: [cast(1)]);

        expect(find.text('Cast'), findsOneWidget);
        expect(find.text('Crew'), findsNothing);
      },
    );

    testWidgetsWithStubbedImages(
      'shows only the crew section when there is no cast',
      (tester) async {
        await pumpList(tester, crew: [crew(1)]);

        expect(find.text('Cast'), findsNothing);
        expect(find.text('Crew'), findsOneWidget);
      },
    );

    testWidgetsWithStubbedImages('each section has its own "see all" button', (
      tester,
    ) async {
      await pumpList(tester, cast: [cast(1)], crew: [crew(1)]);

      expect(find.text('Посмотреть все'), findsNWidgets(2));
    });

    testWidgetsWithStubbedImages(
      'a cast card shows the name and the character',
      (tester) async {
        await pumpList(tester, cast: [cast(1)]);

        expect(find.text('Actor 1'), findsOneWidget);
        expect(find.text('Role 1'), findsOneWidget);
      },
    );

    testWidgetsWithStubbedImages(
      'a crew card shows the name and the first job only',
      (tester) async {
        await pumpList(tester, crew: [crew(1)]);

        expect(find.text('Crew 1'), findsOneWidget);
        expect(find.text('Director'), findsOneWidget);
        expect(find.text('Writer'), findsNothing);
      },
    );

    testWidgetsWithStubbedImages('shows at most ten people per section', (
      tester,
    ) async {
      await pumpList(
        tester,
        cast: [for (var i = 1; i <= 12; i++) cast(i)],
        crew: [for (var i = 1; i <= 12; i++) crew(i)],
      );

      expect(find.text('Actor 10'), findsOneWidget);
      expect(find.text('Actor 11'), findsNothing);
      expect(find.text('Crew 10'), findsOneWidget);
      expect(find.text('Crew 11'), findsNothing);
    });

    testWidgetsWithStubbedImages('a person without a job has no subtitle', (
      tester,
    ) async {
      final person = crew(1).copyWith(jobs: const []);
      useScreen(tester, width: 3000);
      await pumpApp(
        tester,
        MovieDetailCastCrewList(movie: testMovie(1).copyWith(crew: [person])),
      );

      expect(find.text('Crew 1'), findsOneWidget);
      expect(find.text('Director'), findsNothing);
    });
  });
}
