import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../../core/storage/guest_token_storage.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../actions/require_cart_auth.dart';
import '../../data/cart_api.dart';
import '../../data/cart_repository.dart';
import '../../data/models/add_cart_item_request.dart';
import '../../data/models/apply_cart_promo_request.dart';
import '../../data/models/cart_snapshot.dart';
import '../../data/models/money_amount.dart';
import '../../data/models/remote_cart_item.dart';
import '../../data/models/update_cart_item_request.dart';

final cartApiProvider = Provider<CartApi>((ref) {
  return CartApi(ref.watch(dioProvider));
});

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository(
    ref.watch(cartApiProvider),
    ref.watch(guestTokenStorageProvider),
    ref.watch(tokenStorageProvider),
  );
});

final remoteCartProvider =
    AsyncNotifierProvider<RemoteCartNotifier, CartSnapshot?>(
  RemoteCartNotifier.new,
);

class RemoteCartNotifier extends AsyncNotifier<CartSnapshot?> {
  @override
  Future<CartSnapshot?> build() async {
    // Reload cart when the user logs in/out so the header badge stays correct.
    ref.watch(authSessionProvider.select((session) => session.isAuthenticated));
    return _loadCart();
  }

  Future<void> refresh() async {
    // Keep the previous snapshot while refreshing so the badge doesn't flash to 0.
    if (!state.hasValue) {
      state = const AsyncLoading();
    }
    state = await AsyncValue.guard(_loadCart);
  }

  Future<void> _dropGuestTokenWhenLoggedIn() async {
    if (!ref.read(authSessionProvider).isAuthenticated) return;
    await ref.read(guestTokenStorageProvider).clear();
  }

  Future<CartSnapshot> addItem({
    required int productId,
    int? productVariantId,
    required int quantity,
  }) async {
    if (ref.read(authSessionProvider).isGuest) {
      throw const CartAuthRequiredException();
    }

    await _dropGuestTokenWhenLoggedIn();

    final previous = state.asData?.value;
    if (previous != null && quantity > 0) {
      state = AsyncData(
        _optimisticAdd(
          previous,
          productId: productId,
          productVariantId: productVariantId ?? 0,
          quantity: quantity,
        ),
      );
    }

    try {
      final cart = await ref.read(cartRepositoryProvider).addItem(
            AddCartItemRequest(
              productId: productId,
              productVariantId: productVariantId,
              quantity: quantity,
            ),
          );
      state = AsyncData(cart.withStableItemOrder(previous));
      return cart;
    } catch (_) {
      if (previous != null) {
        state = AsyncData(previous);
      }
      rethrow;
    }
  }

  CartSnapshot _optimisticAdd(
    CartSnapshot previous, {
    required int productId,
    required int productVariantId,
    required int quantity,
  }) {
    final items = <RemoteCartItem>[];
    var found = false;
    for (final item in previous.items) {
      if (!found && item.productId == productId) {
        found = true;
        items.add(item.copyWith(quantity: item.quantity + quantity));
      } else {
        items.add(item);
      }
    }
    if (!found) {
      items.add(
        RemoteCartItem(
          id: -productId,
          productId: productId,
          productVariantId: productVariantId,
          name: '',
          volume: '',
          quantity: quantity,
          unitPrice: const MoneyAmount(
            amount: '0',
            currency: 'UZS',
            formatted: '0',
          ),
          lineTotal: const MoneyAmount(
            amount: '0',
            currency: 'UZS',
            formatted: '0',
          ),
          image: '',
        ),
      );
    }

    return previous.copyWith(
      items: items,
      itemCount: previous.itemCount + quantity,
    );
  }

  Future<CartSnapshot> updateItem({
    required int itemId,
    required int quantity,
  }) async {
    await _dropGuestTokenWhenLoggedIn();
    final previous = state.asData?.value;

    // Optimistic update so the tapped row doesn't jump while waiting.
    if (previous != null) {
      state = AsyncData(
        previous.copyWith(
          items: [
            for (final item in previous.items)
              if (item.id == itemId)
                item.copyWith(quantity: quantity)
              else
                item,
          ],
          itemCount: previous.items.fold<int>(
            0,
            (sum, item) =>
                sum + (item.id == itemId ? quantity : item.quantity),
          ),
        ),
      );
    }

    try {
      final cart = await ref.read(cartRepositoryProvider).updateItem(
            itemId,
            UpdateCartItemRequest(quantity: quantity),
          );
      state = AsyncData(cart.withStableItemOrder(previous));
      return cart;
    } catch (_) {
      if (previous != null) {
        state = AsyncData(previous);
      }
      rethrow;
    }
  }

  Future<CartSnapshot> removeItem({
    required int itemId,
  }) async {
    await _dropGuestTokenWhenLoggedIn();
    final previous = state.asData?.value;

    if (previous != null) {
      final remaining = [
        for (final item in previous.items)
          if (item.id != itemId) item,
      ];
      state = AsyncData(
        previous.copyWith(
          items: remaining,
          itemCount: remaining.fold<int>(
            0,
            (sum, item) => sum + item.quantity,
          ),
        ),
      );
    }

    try {
      final cart = await ref.read(cartRepositoryProvider).removeItem(itemId);
      state = AsyncData(cart.withStableItemOrder(previous));
      return cart;
    } catch (_) {
      if (previous != null) {
        state = AsyncData(previous);
      }
      rethrow;
    }
  }

  Future<CartSnapshot> applyPromoCode(String code) async {
    await _dropGuestTokenWhenLoggedIn();
    final previous = state.asData?.value;
    final trimmed = code.trim();
    final cart = await ref.read(cartRepositoryProvider).applyPromo(
          ApplyCartPromoRequest(code: trimmed),
        );
    final withCode = cart.promoCode.trim().isNotEmpty
        ? cart
        : cart.copyWith(promoCode: trimmed);
    state = AsyncData(withCode.withStableItemOrder(previous));
    return withCode;
  }

  Future<void> clearItems() async {
    await _dropGuestTokenWhenLoggedIn();
    final previous = state.asData?.value;
    final ids = [
      for (final item in previous?.items ?? const <RemoteCartItem>[]) item.id,
    ];
    if (ids.isEmpty) return;

    if (previous != null) {
      state = AsyncData(
        previous.copyWith(items: const [], itemCount: 0),
      );
    }

    Object? failure;
    for (final id in ids) {
      try {
        await ref.read(cartRepositoryProvider).removeItem(id);
      } catch (error) {
        failure = error;
        break;
      }
    }

    try {
      state = AsyncData(await _loadCart());
    } catch (_) {
      if (failure != null && previous != null) {
        state = AsyncData(previous);
      }
    }

    if (failure != null) throw failure;
  }

  Future<CartSnapshot> removePromoCode() async {
    await _dropGuestTokenWhenLoggedIn();
    final previous = state.asData?.value;
    final cart = await ref.read(cartRepositoryProvider).removePromo();
    state = AsyncData(cart.withStableItemOrder(previous));
    return cart;
  }

  Future<CartSnapshot?> _loadCart() async {
    final cart = await ref.read(cartRepositoryProvider).fetchCart();

    // After a successful authenticated cart load, drop any leftover guest
    // token from a deferred login merge.
    if (ref.read(authSessionProvider).isAuthenticated) {
      final guestToken =
          await ref.read(guestTokenStorageProvider).readGuestToken();
      if (guestToken != null && guestToken.isNotEmpty) {
        await ref.read(guestTokenStorageProvider).clear();
      }
    }

    return cart;
  }
}

Future<void> refreshRemoteCart(WidgetRef ref) {
  return ref.read(remoteCartProvider.notifier).refresh();
}
