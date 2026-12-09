import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/pickup_store.dart';
import 'delivery_methods_provider.dart';

final orderStoresProvider = FutureProvider<List<PickupStore>>((ref) async {
  return ref.read(ordersRepositoryProvider).fetchStores();
});
