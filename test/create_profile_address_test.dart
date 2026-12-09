import 'package:flutter_test/flutter_test.dart';

import 'package:carpro_uz/features/auth/data/models/message_response.dart';
import 'package:carpro_uz/features/profile/data/models/create_profile_address_request.dart';
import 'package:carpro_uz/features/profile/data/models/create_profile_address_result.dart';

void main() {
  test('builds POST /v1/profile/addresses request body', () {
    final body = const CreateProfileAddressRequest(
      title: 'Home',
      city: 'Tashkent',
      street: 'Amir Temur 1',
      apartment: '12',
      entrance: '2',
      floor: '4',
      recipientName: 'Ivan',
      phone: '+998901112233',
      comment: 'call',
      country: 'UZ',
      latitude: 41.3111,
      longitude: 69.2797,
    ).toJson();

    expect(body['title'], 'Home');
    expect(body['city'], 'Tashkent');
    expect(body['street'], 'Amir Temur 1');
    expect(body['recipient_name'], 'Ivan');
    expect(body['country'], 'UZ');
    expect(body['latitude'], 41.3111);
    expect(body['longitude'], 69.2797);
  });

  test('parses POST /v1/profile/addresses response schema', () {
    final result = CreateProfileAddressResult.fromResponse({
      'data': {
        'id': '10',
        'title': 'Home',
        'city': 'Tashkent',
        'street': 'Amir Temur 1',
        'apartment': '12',
        'entrance': '2',
        'floor': '4',
        'recipient_name': 'Ivan',
        'phone': '+998901112233',
        'comment': 'call',
        'country': 'UZ',
        'latitude': '41.3111',
        'longitude': '69.2797',
        'full_line': 'Tashkent, Amir Temur 1',
        'is_primary': true,
        'created_at': '2024-01-01T00:00:00Z',
        'updated_at': '2024-01-01T00:00:00Z',
      },
      'message': 'Адрес сохранён',
    });

    expect(result.message, 'Адрес сохранён');
    expect(result.address.id, '10');
    expect(result.address.isPrimary, isTrue);
    expect(result.address.latitude, 41.3111);
  });

  test('reuses write body for PUT /v1/profile/addresses/{address}', () {
    final body = const CreateProfileAddressRequest(
      title: 'Home',
      city: 'Tashkent',
      street: 'Updated street',
      apartment: '',
      entrance: '',
      floor: '',
      recipientName: 'Ivan',
      phone: '+998901112233',
      comment: '',
      country: 'UZ',
      latitude: 41.3,
      longitude: 69.2,
    ).toJson();

    expect(body['street'], 'Updated street');
    expect(body['latitude'], 41.3);
    expect(body['longitude'], 69.2);
  });

  test('parses DELETE /v1/profile/addresses/{address} message', () {
    final response = MessageResponse.fromJson({
      'message': 'Адрес удалён',
    });

    expect(response.message, 'Адрес удалён');
  });

  test('parses POST /v1/profile/addresses/{address}/primary response', () {
    final result = CreateProfileAddressResult.fromResponse({
      'data': {
        'id': '3',
        'title': 'Home',
        'city': 'Tashkent',
        'street': 'Amir Temur 1',
        'apartment': '',
        'entrance': '',
        'floor': '',
        'recipient_name': 'Ivan',
        'phone': '+998901112233',
        'comment': '',
        'country': 'UZ',
        'latitude': '41.3',
        'longitude': '69.2',
        'full_line': 'Tashkent, Amir Temur 1',
        'is_primary': true,
        'created_at': '2024-01-01T00:00:00Z',
        'updated_at': '2024-01-02T00:00:00Z',
      },
      'message': 'Основной адрес обновлён',
    });

    expect(result.message, 'Основной адрес обновлён');
    expect(result.address.id, '3');
    expect(result.address.isPrimary, isTrue);
  });
}
