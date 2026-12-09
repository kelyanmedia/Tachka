import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../auth/presentation/widgets/like_icon.dart';
import '../../../home/presentation/models/home_models.dart';
import '../providers/wishlist_provider.dart';

class ProductFavoriteButton extends ConsumerWidget {
  const ProductFavoriteButton({
    super.key,
    required this.product,
    this.isOnDarkBackground = true,
    this.interactive = true,
    this.outlineColor,
    this.size,
  });

  final HomeProductItem product;
  final bool isOnDarkBackground;
  final bool interactive;
  final Color? outlineColor;
  final double? size;

  static const mutedOutline = Color(0x80A1988F);

  static Future<void> toggleWithFeedback({
    required BuildContext context,
    required WidgetRef ref,
    required HomeProductItem product,
  }) async {
    if (ref.read(authSessionProvider).isGuest) {
      if (!context.mounted) return;
      await context.push(RouteNames.login);
      return;
    }

    await ref.read(wishlistControllerProvider).toggle(product);
  }

  Color _outlineColor(BuildContext context, bool isDark) {
    final palette = context.palette;
    if (isDark) return palette.sectionArrow;
    return isOnDarkBackground ? palette.onAccent : palette.title;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLiked = ref.watch(isProductInWishlistProvider(product.id));

    final icon = LikeIcon(
      isLiked: isLiked,
      color: outlineColor ?? _outlineColor(context, isDark),
      useFigmaFrame: false,
      size: size,
    );

    if (!interactive) return icon;

    return GestureDetector(
      onTap: () => toggleWithFeedback(
        context: context,
        ref: ref,
        product: product,
      ),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: icon,
      ),
    );
  }
}
