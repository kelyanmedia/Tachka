import 'package:carpro_uz/features/orders/data/models/pickup_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PickupStore parses API payload', () {
    final stores = PickupStore.listFromResponse({
      'data': [
        {
          'id': 1,
          'name': 'CARPRO Store',
          'address': 'Amir Temur 51',
          'phone': '+998901234567',
          'latitude': '41.311081',
          'longitude': '69.279737',
        },
      ],
    });

    expect(stores, hasLength(1));
    expect(stores.first.id, 1);
    expect(stores.first.name, 'CARPRO Store');
    expect(stores.first.address, 'Amir Temur 51');
    expect(stores.first.phone, '+998901234567');
    expect(stores.first.latitude, closeTo(41.311081, 0.000001));
    expect(stores.first.longitude, closeTo(69.279737, 0.000001));
    expect(stores.first.displayAddress, 'CARPRO Store\nAmir Temur 51');
  });
}
