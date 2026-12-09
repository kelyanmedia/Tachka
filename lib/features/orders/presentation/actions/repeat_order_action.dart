import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/network/api_exception.dart';
import '../../../cart/presentation/providers/remote_cart_provider.dart';
import '../../../profile/presentation/models/order.dart';

Future<void> repeatOrderToCart(
  BuildContext context,
  WidgetRef ref,
  Order order,
) async {
  final repeatableItems =
      order.items.where((item) => item.canRepeatToCart).toList(growable: false);

  if (repeatableItems.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('orders.repeat_unavailable'.tr())),
    );
    return;
  }

  try {
    final cartNotifier = ref.read(remoteCartProvider.notifier);

    for (final item in repeatableItems) {
      await cartNotifier.addItem(
        productId: item.productId!,
        productVariantId: item.productVariantId!,
        quantity: item.quantity > 0 ? item.quantity : 1,
      );
    }

    if (!context.mounted) return;

    context.go(RouteNames.cart);
  } on ApiException catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.message)),
    );
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('auth.request_failed'.tr())),
    );
  }
}
