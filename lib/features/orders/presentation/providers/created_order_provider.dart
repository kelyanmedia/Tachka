import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/create_order_result.dart';
import '../providers/delivery_methods_provider.dart';
import '../../../profile/presentation/providers/orders_provider.dart';

final createdOrderProvider =
    FutureProvider.family<CreatedOrder?, String>((ref, orderNumber) async {
  final normalized = orderNumber.trim();
  if (normalized.isEmpty) {
    return null;
  }

  try {
    return await ref
        .read(ordersRepositoryProvider)
        .fetchOrderByNumber(normalized);
  } catch (_) {
    final cachedOrders = ref.read(ordersProvider).asData?.value;
    if (cachedOrders != null) {
      for (final order in cachedOrders) {
        if (order.id == normalized || order.number == normalized) {
          return CreatedOrder(
            id: order.apiId,
            orderNumber: order.number,
            status: OrderStatusInfo(
              value: order.statusValue,
              label: order.statusLabel ?? '',
            ),
            createdAt: order.date.toIso8601String(),
          );
        }
      }
    }
    rethrow;
  }
});
