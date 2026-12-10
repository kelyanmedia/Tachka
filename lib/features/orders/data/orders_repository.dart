import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'models/bts_models.dart';
import 'models/cancel_order_request.dart';
import 'models/create_order_request.dart';
import 'models/create_order_result.dart';
import 'models/delivery_method.dart';
import 'models/delivery_quote.dart';
import 'models/orders_page_result.dart';
import 'models/payment_resource.dart';
import 'models/pickup_store.dart';
import 'orders_api.dart';

class OrdersRepository {
  const OrdersRepository(this._api);

  final OrdersApi _api;

  Future<List<DeliveryMethod>> fetchDeliveryMethods() async {
    try {
      return await _api.fetchDeliveryMethods();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<DeliveryQuote> fetchDeliveryQuote({
    required String address,
    required double latitude,
    required double longitude,
    required String deliveryMethodCode,
    String promocode = '',
  }) async {
    try {
      return await _api.fetchDeliveryQuote(
        address: address,
        latitude: latitude,
        longitude: longitude,
        deliveryMethodCode: deliveryMethodCode,
        promocode: promocode,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<BtsDirectoryItem>> fetchBtsDirectory({
    String? regionCode,
    String? cityCode,
    String language = 'ru',
  }) async {
    try {
      return await _api.fetchBtsDirectory(
        regionCode: regionCode,
        cityCode: cityCode,
        language: language,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<AddressSuggestion>> fetchAddressSuggestions(String query) async {
    try {
      return await _api.fetchAddressSuggestions(query);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<ResolvedAddress> resolveAddress(
    String placeId, {
    bool forBts = false,
  }) async {
    try {
      return await _api.resolveAddress(placeId, forBts: forBts);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<List<PickupStore>> fetchStores() async {
    try {
      return await _api.fetchStores();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<OrdersPageResult> fetchOrders({int page = 1}) async {
    try {
      return await _api.fetchOrders(page: page);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<CreateOrderResult> createOrder(CreateOrderRequest request) async {
    try {
      return await _api.createOrder(request);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<CreatedOrder> fetchOrderByNumber(String orderNumber) async {
    try {
      return await _api.fetchOrderByNumber(orderNumber);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<AppPayment> initializePayment({
    required int orderId,
    required String provider,
    String accessToken = '',
  }) async {
    try {
      return await _api.initializePayment(
        orderId: orderId,
        provider: provider,
        accessToken: accessToken,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<AppPayment> fetchPayment({
    required int paymentId,
    String accessToken = '',
  }) async {
    try {
      return await _api.fetchPayment(
        paymentId: paymentId,
        accessToken: accessToken,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<String> cancelOrder({
    required int orderId,
    required String cancelReason,
  }) async {
    try {
      return await _api.cancelOrder(
        orderId,
        CancelOrderRequest(cancelReason: cancelReason),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
