import 'package:flutter_test/flutter_test.dart';

import 'package:carpro_uz/features/profile/data/models/remote_user_profile.dart';

void main() {
  test('parses /v1/profile response schema', () {
    final profile = RemoteUserProfile.fromResponse({
      'data': {
        'id': '42',
        'name': 'Ivan Petrov',
        'email': 'ivan@example.com',
        'phone': '+998901112233',
        'email_verified': true,
        'phone_verified': true,
        'birthday': '1995-05-20',
        'avatar': 'https://example.com/avatar.png',
        'locale': 'ru',
        'subscribe_news': true,
        'created_at': '2024-01-15T10:00:00Z',
      },
    });

    expect(profile.id, '42');
    expect(profile.name, 'Ivan Petrov');
    expect(profile.email, 'ivan@example.com');
    expect(profile.phone, '+998901112233');
    expect(profile.emailVerified, isTrue);
    expect(profile.phoneVerified, isTrue);
    expect(profile.birthday, DateTime.parse('1995-05-20'));
    expect(profile.avatar, 'https://example.com/avatar.png');
    expect(profile.locale, 'ru');
    expect(profile.subscribeNews, isTrue);
    expect(profile.createdAt, isNotNull);

    final ui = profile.toUserProfile();
    expect(ui.fullName, 'Ivan Petrov');
    expect(ui.email, 'ivan@example.com');
    expect(ui.phone, '+998901112233');
    expect(ui.birthDate, DateTime.parse('1995-05-20'));
    expect(ui.avatarPath, 'https://example.com/avatar.png');
  });

  test('parses nested avatar object and avatar_url', () {
    final fromObject = RemoteUserProfile.fromResponse({
      'data': {
        'id': 1,
        'name': 'Ali',
        'avatar': {
          'url': '/storage/avatars/ali.jpg',
          'thumb': '/storage/avatars/ali-thumb.jpg',
        },
      },
    });
    expect(
      fromObject.avatar,
      'https://carpro.uz/storage/avatars/ali.jpg',
    );

    final fromUrlKey = RemoteUserProfile.fromResponse({
      'data': {
        'id': 2,
        'name': 'Vali',
        'avatar_url': 'https://cdn.carpro.uz/u.png',
      },
    });
    expect(fromUrlKey.avatar, 'https://cdn.carpro.uz/u.png');
  });

  test('maps stored avatar filename to /storage/avatars URL', () {
    final profile = RemoteUserProfile.fromResponse({
      'data': {
        'id': 3,
        'name': 'Ulugbek',
        'avatar': 'f4h0PhFYTjimOVwhLIwOf45CRMXJCdz1PGQCX9ar.jpg',
      },
    });

    expect(
      profile.avatar,
      'https://carpro.uz/storage/avatars/f4h0PhFYTjimOVwhLIwOf45CRMXJCdz1PGQCX9ar.jpg',
    );
  });

  test('parses live GET /v1/profile avatar URL', () {
    final profile = RemoteUserProfile.fromResponse({
      'data': {
        'id': 5,
        'name': 'Otabek Ibrokhimov',
        'email': 'otabekibrokhimov455@gmail.com',
        'phone': '+998937239333',
        'email_verified': false,
        'phone_verified': true,
        'birthday': '2003-02-01',
        'avatar':
            'https://carpro.uz/storage/avatars/ibfFS9OhUMKK7QQwfmB8lNmgkBdNhk4rnaMaqtpA.jpg',
        'locale': 'ru',
        'subscribe_news': false,
        'created_at': '2026-06-29T01:04:20+05:00',
      },
    });

    expect(
      profile.avatar,
      'https://carpro.uz/storage/avatars/ibfFS9OhUMKK7QQwfmB8lNmgkBdNhk4rnaMaqtpA.jpg',
    );
    expect(
      profile.toUserProfile().avatarPath,
      'https://carpro.uz/storage/avatars/ibfFS9OhUMKK7QQwfmB8lNmgkBdNhk4rnaMaqtpA.jpg',
    );
  });

  test('keeps relative storage avatar path', () {
    final profile = RemoteUserProfile.fromResponse({
      'data': {
        'id': 4,
        'name': 'Ulugbek',
        'avatar':
            '/storage/avatars/f4h0PhFYTjimOVwhLIwOf45CRMXJCdz1PGQCX9ar.jpg',
      },
    });

    expect(
      profile.avatar,
      'https://carpro.uz/storage/avatars/f4h0PhFYTjimOVwhLIwOf45CRMXJCdz1PGQCX9ar.jpg',
    );
  });
}
