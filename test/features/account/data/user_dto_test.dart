import 'package:flutter_test/flutter_test.dart';
import 'package:moviex/features/account/data/models/user_avatar.dart';
import 'package:moviex/features/account/data/models/user_dto.dart';

import '../../../helpers/account_fixtures.dart';

void main() {
  group('UserDto -> User', () {
    test('maps a full TMDB account', () {
      final user = UserDto.fromJson(userJson()).toEntity();

      expect(user.id, 1);
      expect(user.username, 'alice');
      expect(user.name, 'Alice');
      expect(user.description, 'Hello there');
      expect(user.avatarUrl, 'https://image.tmdb.org/t/p/original/avatar.jpg');
    });

    test(
      'language comes from iso_639_1, country from the regional settings',
      () {
        final user = UserDto.fromJson(userJson()).toEntity();

        // The regional settings say "ru", but the user language is iso_639_1.
        expect(user.language, 'en');
        expect(user.country, 'RU');
      },
    );

    test('id, name and username are required, the rest is optional', () {
      final user = UserDto.fromJson({'id': 1, 'name': 'Bob', 'username': 'bob'})
          .toEntity();

      expect(user.username, 'bob');
      expect(user.description, isNull);
      expect(user.avatarUrl, isNull);
      expect(user.language, isNull);
      expect(user.country, isNull);
    });

    test('a response without a username throws', () {
      expect(
        () => UserDto.fromJson({'id': 1, 'name': 'A'}),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('UserAvatar.avatarUrl', () {
    test('prefers the TMDB avatar', () {
      final avatar = UserAvatar(
        tmdb: TmdbAvatar(avatarPath: '/a.jpg'),
        gravatar: Gravatar(hash: 'abc'),
      );

      expect(avatar.avatarUrl, 'https://image.tmdb.org/t/p/original/a.jpg');
    });

    test('falls back to Gravatar', () {
      final avatar = UserAvatar(gravatar: Gravatar(hash: 'abc'));

      expect(avatar.avatarUrl, 'https://gravatar.com/avatar/abc');
    });

    test('an empty TMDB path falls back to Gravatar', () {
      final avatar = UserAvatar(
        tmdb: TmdbAvatar(avatarPath: ''),
        gravatar: Gravatar(hash: 'abc'),
      );

      expect(avatar.avatarUrl, 'https://gravatar.com/avatar/abc');
    });

    test('is null when there is nothing to show', () {
      expect(UserAvatar().avatarUrl, isNull);
      expect(
        UserAvatar(
          tmdb: TmdbAvatar(avatarPath: ''),
          gravatar: Gravatar(hash: ''),
        ).avatarUrl,
        isNull,
      );
    });
  });
}
