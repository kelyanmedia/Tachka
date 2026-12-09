import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../profile/presentation/models/order.dart';
import '../../../profile/presentation/providers/orders_provider.dart';
import '../providers/delivery_methods_provider.dart';
import '../providers/order_detail_provider.dart';

/// API helper for cancel. Not wired in UI until design includes it.
Future<String> cancelOrder(
  WidgetRef ref, {
  required Order order,
  required String cancelReason,
}) async {
  final orderId = order.apiId > 0
      ? order.apiId
      : int.tryParse(order.id) ?? 0;

  if (orderId <= 0) {
    throw const ApiException('Order id is missing.');
  }

  final reason = cancelReason.trim();
  if (reason.isEmpty) {
    throw ApiException('orders.cancel_reason_required'.tr());
  }

  final message = await ref.read(ordersRepositoryProvider).cancelOrder(
        orderId: orderId,
        cancelReason: reason,
      );

  ref.invalidate(ordersProvider);
  ref.invalidate(orderDetailProvider(order.id));
  if (order.number != order.id) {
    ref.invalidate(orderDetailProvider(order.number));
  }

  return message;
}
