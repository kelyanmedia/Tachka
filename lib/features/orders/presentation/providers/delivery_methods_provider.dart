import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/models/delivery_method.dart';
import '../../data/orders_api.dart';
import '../../data/orders_repository.dart';

final ordersApiProvider = Provider<OrdersApi>((ref) {
  return OrdersApi(ref.watch(dioProvider));
});

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepository(ref.watch(ordersApiProvider));
});

final deliveryMethodsProvider = FutureProvider<List<DeliveryMethod>>((ref) async {
  return ref.read(ordersRepositoryProvider).fetchDeliveryMethods();
});
