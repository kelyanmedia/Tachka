import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/create_order_request.dart';
import '../../data/models/create_order_result.dart';
import '../../data/models/payment_resource.dart';
import '../../../products/presentation/providers/product_detail_provider.dart';
import 'delivery_methods_provider.dart';

Future<CreateOrderResult> submitOrder(
  WidgetRef ref,
  CreateOrderRequest request,
) async {
  final result = await ref.read(ordersRepositoryProvider).createOrder(request);
  // The server took the ordered items off stock — show the new counts.
  if (ref.context.mounted) invalidateProductStock(ref);
  return result;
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
