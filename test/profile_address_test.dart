import 'package:flutter_test/flutter_test.dart';

import 'package:carpro_uz/features/profile/data/models/profile_address.dart';

void main() {
  test('parses /v1/profile/addresses response schema', () {
    final addresses = ProfileAddress.listFromResponse({
      'data': [
        {
          'id': '2',
          'title': 'Office',
          'city': 'Tashkent',
          'street': 'Navoi 10',
          'apartment': '5',
          'entrance': '1',
          'floor': '3',
          'recipient_name': 'Ivan',
          'phone': '+998901112233',
          'comment': '',
          'country': 'UZ',
          'latitude': '41.3111',
          'longitude': '69.2797',
          'full_line': 'Tashkent, Navoi 10, кв. 5',
          'is_primary': false,
          'created_at': '2024-01-01T00:00:00Z',
          'updated_at': '2024-01-02T00:00:00Z',
        },
        {
          'id': '1',
          'title': 'Home',
          'city': 'Tashkent',
          'street': 'Amir Temur 1',
          'apartment': '',
          'entrance': '',
          'floor': '',
          'recipient_name': 'Ivan',
          'phone': '+998901112233',
          'comment': 'call',
          'country': 'UZ',
          'latitude': '41.3',
          'longitude': '69.2',
          'full_line': '',
          'is_primary': true,
          'created_at': '2024-01-01T00:00:00Z',
          'updated_at': '2024-01-02T00:00:00Z',
        },
      ],
    });

    expect(addresses, hasLength(2));
    expect(addresses.first.id, '1');
    expect(addresses.first.isPrimary, isTrue);
    expect(addresses.first.displayLine, 'Tashkent, Amir Temur 1');
    expect(addresses.first.latitude, 41.3);
    expect(addresses.first.longitude, 69.2);

    final ui = addresses.first.toDeliveryAddress();
    expect(ui.text, 'Tashkent, Amir Temur 1');
    expect(ui.point?.latitude, 41.3);

    expect(addresses[1].fullLine, 'Tashkent, Navoi 10, кв. 5');
    expect(addresses[1].displayLine, 'Tashkent, Navoi 10, кв. 5');
  });

  test('parses GET /v1/profile/addresses/{address} response schema', () {
    final address = ProfileAddress.fromResponse({
      'data': {
        'id': '7',
        'title': 'Home',
        'city': 'Tashkent',
        'street': 'Amir Temur 1',
        'apartment': '12',
        'entrance': '1',
        'floor': '2',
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
    });

    expect(address.id, '7');
    expect(address.apiId, 7);
    expect(address.isPrimary, isTrue);
    expect(address.displayLine, 'Tashkent, Amir Temur 1');
  });
}
