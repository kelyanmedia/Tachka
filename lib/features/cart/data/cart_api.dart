import 'package:dio/dio.dart';

import 'models/add_cart_item_request.dart';
import 'models/apply_cart_promo_request.dart';
import 'models/cart_snapshot.dart';
import 'models/update_cart_item_request.dart';

abstract final class CartEndpoints {
  static const cart = '/v1/cart';
  static const cartItems = '/v1/cart/items';
  static const cartPromo = '/v1/cart/promo';
}

class CartApi {
  const CartApi(this._dio);

  final Dio _dio;

  Future<CartFetchResult> fetchCart() async {
    final response = await _dio.get<Map<String, dynamic>>(CartEndpoints.cart);

    return CartFetchResult.fromJson(response.data ?? {});
  }

  Future<CartFetchResult> addItem(AddCartItemRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      CartEndpoints.cartItems,
      data: request.toJson(),
    );

    return CartFetchResult.fromJson(response.data ?? {});
  }

  Future<CartFetchResult> updateItem(
    int itemId,
    UpdateCartItemRequest request,
  ) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '${CartEndpoints.cartItems}/$itemId',
      data: request.toJson(),
    );

    return CartFetchResult.fromJson(response.data ?? {});
  }

  Future<CartFetchResult> removeItem(int itemId) async {
    final response = await _dio.delete<Map<String, dynamic>>(
      '${CartEndpoints.cartItems}/$itemId',
    );

    return CartFetchResult.fromJson(response.data ?? {});
  }

  Future<CartFetchResult> applyPromo(ApplyCartPromoRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      CartEndpoints.cartPromo,
      data: request.toJson(),
    );

    return CartFetchResult.fromJson(response.data ?? {});
  }

  Future<CartFetchResult> removePromo() async {
    final response = await _dio.delete<Map<String, dynamic>>(
      CartEndpoints.cartPromo,
    );

    return CartFetchResult.fromJson(response.data ?? {});
  }
}
