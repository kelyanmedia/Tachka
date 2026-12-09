import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/guest_token_storage.dart';
import '../../../core/storage/token_storage.dart';
import 'cart_api.dart';
import 'models/add_cart_item_request.dart';
import 'models/apply_cart_promo_request.dart';
import 'models/cart_snapshot.dart';
import 'models/update_cart_item_request.dart';

class CartRepository {
  const CartRepository(
    this._api,
    this._guestTokenStorage,
    this._tokenStorage,
  );

  final CartApi _api;
  final GuestTokenStorage _guestTokenStorage;
  final TokenStorage _tokenStorage;

  Future<CartSnapshot> fetchCart() async {
    try {
      final result = await _api.fetchCart();
      await _persistGuestToken(result.guestToken);
      return result.cart;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<CartSnapshot> addItem(AddCartItemRequest request) async {
    return _mutateCart(() => _api.addItem(request));
  }

  Future<CartSnapshot> updateItem(
    int itemId,
    UpdateCartItemRequest request,
  ) async {
    return _mutateCart(() => _api.updateItem(itemId, request));
  }

  Future<CartSnapshot> removeItem(int itemId) async {
    return _mutateCart(() => _api.removeItem(itemId));
  }

  Future<CartSnapshot> applyPromo(ApplyCartPromoRequest request) async {
    return _mutateCart(() => _api.applyPromo(request));
  }

  Future<CartSnapshot> removePromo() async {
    return _mutateCart(() => _api.removePromo());
  }

  Future<CartSnapshot> _mutateCart(
    Future<CartFetchResult> Function() request,
  ) async {
    try {
      final result = await request();
      await _persistGuestToken(result.guestToken);
      return result.cart;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> _persistGuestToken(String? guestToken) async {
    // A logged-in cart response must not store the guest token again.
    // The next request would send both tokens and the backend can merge
    // the same items a second time, so the badge count grows.
    final accessToken = await _tokenStorage.readAccessToken();
    if (accessToken != null && accessToken.isNotEmpty) {
      return;
    }
    if (guestToken != null && guestToken.isNotEmpty) {
      await _guestTokenStorage.writeGuestToken(guestToken);
    }
  }
}
