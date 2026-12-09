import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/presentation/models/order.dart';
import '../../../profile/presentation/providers/orders_provider.dart';
import '../mappers/order_mapper.dart';
import 'delivery_methods_provider.dart';

final orderDetailProvider = FutureProvider.family<Order?, String>(
  (ref, orderNumber) async {
    final normalized = orderNumber.trim();
    if (normalized.isEmpty) {
      return null;
    }

    try {
      final createdOrder = await ref
          .read(ordersRepositoryProvider)
          .fetchOrderByNumber(normalized);
      return mapCreatedOrderToProfileOrder(createdOrder);
    } catch (_) {
      final cachedOrders = ref.read(ordersProvider).asData?.value;
      if (cachedOrders != null) {
        for (final order in cachedOrders) {
          if (order.id == normalized || order.number == normalized) {
            return order;
          }
        }
      }
      rethrow;
    }
  },
);
