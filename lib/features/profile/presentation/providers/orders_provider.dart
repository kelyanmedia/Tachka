import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../orders/presentation/mappers/order_mapper.dart';
import '../../../orders/presentation/providers/delivery_methods_provider.dart';
import '../models/order.dart';

final orderFilterProvider = StateProvider<OrderFilter>((ref) => OrderFilter.all);

final ordersProvider = FutureProvider<List<Order>>((ref) async {
  final result = await ref.read(ordersRepositoryProvider).fetchOrders();
  return result.orders.map(mapCreatedOrderToProfileOrder).toList(growable: false);
});

final filteredOrdersProvider = Provider<AsyncValue<List<Order>>>((ref) {
  final filter = ref.watch(orderFilterProvider);

  return ref.watch(ordersProvider).whenData((orders) {
    return switch (filter) {
      OrderFilter.all => orders,
      OrderFilter.delivered =>
        orders.where((order) => order.status == OrderStatus.delivered).toList(),
      OrderFilter.cancelled =>
        orders.where((order) => order.status == OrderStatus.cancelled).toList(),
    };
  });
});
