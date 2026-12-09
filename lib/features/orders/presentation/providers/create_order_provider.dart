import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/create_order_request.dart';
import '../../data/models/create_order_result.dart';
import '../../data/models/payment_resource.dart';
import 'delivery_methods_provider.dart';

Future<CreateOrderResult> submitOrder(
  WidgetRef ref,
  CreateOrderRequest request,
) {
  return ref.read(ordersRepositoryProvider).createOrder(request);
}

Future<AppPayment> initializeOrderPayment(
  WidgetRef ref, {
  required int orderId,
  required String provider,
  String accessToken = '',
}) {
  return ref.read(ordersRepositoryProvider).initializePayment(
        orderId: orderId,
        provider: provider,
        accessToken: accessToken,
      );
}

Future<AppPayment> fetchOrderPayment(
  WidgetRef ref, {
  required int paymentId,
  String accessToken = '',
}) {
  return ref.read(ordersRepositoryProvider).fetchPayment(
        paymentId: paymentId,
        accessToken: accessToken,
      );
}
