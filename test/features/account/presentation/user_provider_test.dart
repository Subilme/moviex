import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/core/network/failure_exception.dart';
import 'package:moviex/core/network/failures.dart';
import 'package:moviex/features/account/domain/entities/user.dart';
import 'package:moviex/features/account/presentation/providers/user_provider.dart';

import '../../../helpers/account_fixtures.dart';
import '../../../helpers/fake_dio_adapter.dart';
import '../../../helpers/test_container.dart';

void main() {
  late int status;
  late int served;
  late FakeHttpClientAdapter adapter;

  setUp(() {
    status = 200;
    served = 0;
    adapter = FakeHttpClientAdapter((options) async {
      if (options.path != 'account/$testAccountId') return statusResponse(404);
      if (status != 200) return statusResponse(status);
      return jsonResponse(userJson(name: 'Alice v${++served}'));
    });
  });

  Future<ProviderContainer> start() => makeContainer(dio: makeTestDio(adapter));

  group('userNotifierProvider', () {
    test('loads the logged in user', () async {
      final container = await start();

      final user = await container.read(userNotifierProvider.future);

      expect(user.username, 'alice');
      expect(user.name, 'Alice v1');
      expect(adapter.calls, ['GET account/$testAccountId']);
    });

    test('an invalid token surfaces as UnauthorizedFailure', () async {
      status = 401;
      final container = await start();

      await expectLater(
        container.read(userNotifierProvider.future),
        throwsA(anything),
      );

      expect(
        container.read(userNotifierProvider).error,
        isA<FailureException>().having(
          (e) => e.failure,
          'failure',
          isA<UnauthorizedFailure>(),
        ),
      );
    });

    test('refresh goes through loading and loads fresh data', () async {
      final container = await start();
      final states = <AsyncValue<User>>[];
      container.listen(
        userNotifierProvider,
        (previous, next) => states.add(next),
      );
      await container.read(userNotifierProvider.future);

      await container.read(userNotifierProvider.notifier).refresh();

      expect(states.any((s) => s.isLoading), isTrue);
      expect(
        container.read(userNotifierProvider).requireValue.name,
        'Alice v2',
      );
    });

    test('refresh recovers after a failed first load', () async {
      status = 500;
      final container = await start();
      await expectLater(
        container.read(userNotifierProvider.future),
        throwsA(anything),
      );

      status = 200;
      await container.read(userNotifierProvider.notifier).refresh();

      expect(container.read(userNotifierProvider).hasError, isFalse);
      expect(
        container.read(userNotifierProvider).requireValue.name,
        'Alice v1',
      );
    });
  });
}
