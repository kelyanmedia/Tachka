import 'package:dio/dio.dart';

import 'models/cancel_order_request.dart';
import 'models/create_order_request.dart';
import 'models/create_order_result.dart';
import 'models/delivery_method.dart';
import 'models/delivery_quote.dart';
import 'models/orders_page_result.dart';
import 'models/payment_resource.dart';
import 'models/pickup_store.dart';

abstract final class OrdersEndpoints {
  static const orders = '/v1/orders';
  static const deliveryMethods = '/v1/orders/delivery-methods';
  static const deliveryQuote = '/v1/orders/delivery-quote';
  static const stores = '/v1/orders/stores';

  static String cancel(int orderId) => '$orders/$orderId/cancel';

  static String payment(int orderId) => '$orders/$orderId/payment';

  static String paymentStatus(int paymentId) => '/v1/payments/$paymentId';
}

class OrdersApi {
  const OrdersApi(this._dio);

  final Dio _dio;

  Future<List<DeliveryMethod>> fetchDeliveryMethods() async {
    final response = await _dio.get<Map<String, dynamic>>(
      OrdersEndpoints.deliveryMethods,
    );

    return DeliveryMethod.listFromResponse(response.data ?? {});
  }

  Future<DeliveryQuote> fetchDeliveryQuote({
    required String address,
    required double latitude,
    required double longitude,
    required String deliveryMethodCode,
    String promocode = '',
  }) async {
    final code = promocode.trim();
    final response = await _dio.post<Map<String, dynamic>>(
      OrdersEndpoints.deliveryQuote,
      data: {
        'delivery_address': address,
        'delivery_latitude': latitude,
        'delivery_longitude': longitude,
        'delivery_method_code': deliveryMethodCode,
        'delivery_method': deliveryMethodCode,
        if (code.isNotEmpty) 'promocode': code,
      },
    );

    return DeliveryQuote.fromJson(response.data ?? {});
  }

  Future<List<PickupStore>> fetchStores() async {
    final response = await _dio.get<Map<String, dynamic>>(
      OrdersEndpoints.stores,
    );

    return PickupStore.listFromResponse(response.data ?? {});
  }

  Future<OrdersPageResult> fetchOrders({int page = 1}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      OrdersEndpoints.orders,
      queryParameters: {
        'page': page,
      },
    );

    return OrdersPageResult.fromJson(response.data ?? {});
  }

  Future<CreateOrderResult> createOrder(CreateOrderRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      OrdersEndpoints.orders,
      data: request.toJson(),
    );

    return CreateOrderResult.fromJson(response.data ?? {});
  }

  Future<CreatedOrder> fetchOrderByNumber(String orderNumber) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${OrdersEndpoints.orders}/$orderNumber',
    );

    final data = response.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw FormatException('Invalid order response for number: $orderNumber');
    }

    return CreatedOrder.fromJson(data);
  }

  Future<AppPayment> initializePayment({
    required int orderId,
    required String provider,
    String accessToken = '',
  }) async {
    final token = accessToken.trim();
    final response = await _dio.post<Map<String, dynamic>>(
      OrdersEndpoints.payment(orderId),
      data: {
        'provider': provider,
        if (token.isNotEmpty) 'access_token': token,
      },
    );

    return AppPayment.fromResponse(response.data ?? {});
  }

  Future<AppPayment> fetchPayment({
    required int paymentId,
    String accessToken = '',
  }) async {
    final token = accessToken.trim();
    final response = await _dio.get<Map<String, dynamic>>(
      OrdersEndpoints.paymentStatus(paymentId),
      queryParameters: {
        if (token.isNotEmpty) 'access_token': token,
      },
    );

    return AppPayment.fromResponse(response.data ?? {});
  }

  Future<String> cancelOrder(int orderId, CancelOrderRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      OrdersEndpoints.cancel(orderId),
      data: request.toJson(),
    );

    final message = response.data?['message']?.toString().trim() ?? '';
    if (message.isNotEmpty) {
      return message;
    }

    final data = response.data?['data'];
    if (data is Map<String, dynamic>) {
      final nested = data['message']?.toString().trim() ?? '';
      if (nested.isNotEmpty) {
        return nested;
      }
    }

    return 'Заказ отменён';
  }
}
