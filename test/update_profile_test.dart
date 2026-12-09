import 'package:flutter_test/flutter_test.dart';

import 'package:carpro_uz/features/profile/data/models/update_profile_request.dart';
import 'package:carpro_uz/features/profile/data/models/update_profile_result.dart';

void main() {
  test('builds PATCH /v1/profile request body', () {
    final body = const UpdateProfileRequest(
      name: 'Ivan',
      birthday: null,
      phone: '+998901112233',
      email: 'ivan@example.com',
      locale: 'ru',
      subscribeNews: true,
    ).toJson();

    expect(body['name'], 'Ivan');
    expect(body['birthday'], isNull);
    expect(body['phone'], '+998901112233');
    expect(body['email'], 'ivan@example.com');
    expect(body['locale'], 'ru');
    expect(body['subscribe_news'], isTrue);

    final withBirthday = UpdateProfileRequest(
      name: 'Ivan',
      birthday: DateTime(1995, 5, 20),
      phone: '+998901112233',
      email: 'ivan@example.com',
      locale: 'uz',
      subscribeNews: false,
    ).toJson();

    expect(withBirthday['birthday'], '1995-05-20');
    expect(withBirthday['subscribe_news'], isFalse);
  });

  test('parses PATCH /v1/profile response schema', () {
    final result = UpdateProfileResult.fromResponse({
      'data': {
        'id': '42',
        'name': 'Ivan',
        'email': 'ivan@example.com',
        'phone': '+998901112233',
        'email_verified': true,
        'phone_verified': true,
        'birthday': '1995-05-20',
        'avatar': '',
        'locale': 'ru',
        'subscribe_news': true,
        'created_at': '2024-01-15T10:00:00Z',
      },
      'message': 'Данные профиля обновлены',
    });

    expect(result.message, 'Данные профиля обновлены');
    expect(result.profile.name, 'Ivan');
    expect(result.profile.email, 'ivan@example.com');
  });
}
