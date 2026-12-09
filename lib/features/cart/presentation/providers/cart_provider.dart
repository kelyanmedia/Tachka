import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/api_exception.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../home/presentation/models/home_models.dart';
import '../../data/models/cart_snapshot.dart';
import '../../data/models/remote_cart_item.dart';
import '../actions/require_cart_auth.dart';
import '../models/cart_item.dart';
import 'remote_cart_provider.dart';

final cartItemsProvider = StateProvider<List<CartItem>>((ref) => []);

int _localCartItemCount(List<CartItem> items) {
  return items.fold<int>(0, (sum, item) => sum + item.quantity);
}

int _localCartTotal(List<CartItem> items) {
  return items.fold<int>(0, (sum, item) => sum + item.lineTotal);
}

final cartItemCountProvider = Provider<int>((ref) {
  final remoteCart = ref.watch(remoteCartProvider).asData?.value;
  if (remoteCart != null) {
    return remoteCart.quantityCount;
  }

  return _localCartItemCount(ref.watch(cartItemsProvider));
});

final cartTotalProvider = Provider<int>((ref) {
  final remoteCart = ref.watch(remoteCartProvider);
  final remoteTotal = remoteCart.asData?.value?.totals.grandTotal.amountValue;
  if (remoteTotal != null) {
    return remoteTotal;
  }

  return _localCartTotal(ref.watch(cartItemsProvider));
});

RemoteCartItem? remoteCartLineForProduct(
  CartSnapshot? cart,
  HomeProductItem product,
) {
  final productId = product.productId;
  if (cart == null) return null;

  if (productId != null && productId > 0) {
    for (final item in cart.items) {
      if (item.productId == productId) return item;
    }
  }

  final parsedId = int.tryParse(product.id);
  if (parsedId != null && parsedId > 0) {
    for (final item in cart.items) {
      if (item.productId == parsedId) return item;
    }
  }

  return null;
}

Future<void> addProductToCart(
  WidgetRef ref, {
  required HomeProductItem product,
  required int quantity,
  int volumeIndex = 0,
}) async {
  if (ref.read(authSessionProvider).isGuest) {
    throw const CartAuthRequiredException();
  }

  if (quantity <= 0) {
    return;
  }

  final productId = product.productId;
  if (productId == null || productId <= 0) {
    throw const ApiException('Product is unavailable for cart.');
  }

  final productVariantId = product.variantIdForIndex(volumeIndex);

  await ref.read(remoteCartProvider.notifier).addItem(
        productId: productId,
        productVariantId:
            (productVariantId != null && productVariantId > 0)
                ? productVariantId
                : null,
        quantity: quantity,
      );
}

/// Adds [product] to the cart for one-click checkout without wiping
/// existing cart lines (so backing out of checkout keeps other items).
Future<void> prepareBuyNowCart(
  WidgetRef ref, {
  required HomeProductItem product,
  int volumeIndex = 0,
}) async {
  // Do not wipe the existing cart — backing out of checkout must keep
  // previously added items. Buy-now only ensures this product is in the cart.
  await addProductToCart(
    ref,
    product: product,
    quantity: 1,
    volumeIndex: volumeIndex,
  );
}

Future<void> updateRemoteCartItemQuantity(
  WidgetRef ref, {
  required int itemId,
  required int quantity,
}) async {
  if (quantity <= 0) {
    await removeRemoteCartItem(ref, itemId: itemId);
    return;
  }

  await ref.read(remoteCartProvider.notifier).updateItem(
        itemId: itemId,
        quantity: quantity,
      );
}

Future<void> removeRemoteCartItem(
  WidgetRef ref, {
  required int itemId,
}) async {
  await ref.read(remoteCartProvider.notifier).removeItem(itemId: itemId);
}

Future<void> applyCartPromoCode(WidgetRef ref, String code) async {
  final trimmedCode = code.trim();
  if (trimmedCode.isEmpty) {
    throw const ApiException('Promo code is required.');
  }

  await ref.read(remoteCartProvider.notifier).applyPromoCode(trimmedCode);
}

Future<void> removeCartPromoCode(WidgetRef ref) async {
  await ref.read(remoteCartProvider.notifier).removePromoCode();
}

/// Clears local + remote cart after a successful order create.
Future<void> clearCartAfterOrder(WidgetRef ref) async {
  ref.read(cartItemsProvider.notifier).state = [];

  final notifier = ref.read(remoteCartProvider.notifier);
  try {
    await notifier.refresh();
    final items = List.of(
      ref.read(remoteCartProvider).asData?.value?.items ?? const [],
    );
    for (final item in items) {
      try {
        await notifier.removeItem(itemId: item.id);
      } catch (_) {
        // Continue clearing remaining items.
      }
    }
    await notifier.refresh();
  } catch (_) {
    // Local cart is already empty; remote will resync on next open.
  }
}

void updateCartItemQuantity(WidgetRef ref, String itemId, int quantity) {
  if (quantity <= 0) {
    removeCartItem(ref, itemId);
    return;
  }

  final items = ref.read(cartItemsProvider).map((item) {
    if (item.id == itemId) {
      return item.copyWith(quantity: quantity);
    }
    return item;
  }).toList();

  ref.read(cartItemsProvider.notifier).state = items;
}

void removeCartItem(WidgetRef ref, String itemId) {
  ref.read(cartItemsProvider.notifier).state = ref
      .read(cartItemsProvider)
      .where((item) => item.id != itemId)
      .toList();
}
