import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../core/network/api_exception.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../auth/presentation/widgets/circle_widget_surface.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_remove_confirm_dialog.dart';
import '../../../categories/presentation/widgets/categories_app_bar.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../home/presentation/widgets/recommended_products_sliver.dart';
import '../../../main/presentation/widgets/main_bottom_nav.dart';
import '../actions/require_cart_auth.dart';
import '../providers/remote_cart_provider.dart';
import '../widgets/remote_cart_item_card.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final ScrollController _scrollController = ScrollController(
    keepScrollOffset: false,
  );
  final GlobalKey _cartItemsKey = GlobalKey();

  bool _clearingCart = false;
  bool _scrollSyncScheduled = false;
  int _itemCount = 0;
  double? _cartExtent;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Cart rows sit above the recommendations. When a product is added, that
  /// block grows and would push the viewport down. Keep the pixels the user
  /// is looking at if they have already scrolled past the cart block.
  void _holdScrollIfCartGrew(int itemCount) {
    if (_scrollSyncScheduled) return;

    final grew = itemCount > _itemCount;
    final pixels = _scrollController.hasClients ? _scrollController.offset : 0.0;
    final previousExtent = _cartExtent;
    _itemCount = itemCount;
    _scrollSyncScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollSyncScheduled = false;
      if (!mounted || !_scrollController.hasClients) return;

      final nextExtent = _readCartExtent();
      if (nextExtent == null) return;

      if (grew &&
          previousExtent != null &&
          pixels > previousExtent &&
          nextExtent > previousExtent + 1) {
        final delta = nextExtent - previousExtent;
        final target = (pixels + delta).clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        );
        if ((target - _scrollController.offset).abs() > 0.5) {
          _scrollController.jumpTo(target);
        }
      }
      _cartExtent = nextExtent;
    });
  }

  double? _readCartExtent() {
    final box = _cartItemsKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.size.height;
  }

  Future<void> _clearCart() async {
    if (_clearingCart) return;
    final confirmed = await CartRemoveConfirmDialog.showClearAll(context);
    if (confirmed != true || !mounted || _clearingCart) return;

    setState(() => _clearingCart = true);
    try {
      await ref.read(remoteCartProvider.notifier).clearItems();
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('auth.request_failed'.tr())));
    } finally {
      if (mounted) setState(() => _clearingCart = false);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(remoteCartProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final remoteCart = ref.watch(remoteCartProvider);

    ref.listen(authSessionProvider, (previous, next) {
      if (previous?.isAuthenticated != next.isAuthenticated) {
        ref.read(remoteCartProvider.notifier).refresh();
      }
    });

    final cartItems = remoteCart.asData?.value?.items ?? const [];
    final showClear = cartItems.isNotEmpty || _clearingCart;

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Column(
        children: [
          CategoriesAppBar(
            title: 'cart.title'.tr(),
            showBackButton: false,
            trailing: showClear
                ? _ClearCartButton(
                    enabled: cartItems.isNotEmpty && !_clearingCart,
                    onTap: _clearCart,
                  )
                : null,
          ),
          Expanded(
            child: remoteCart.when(
              loading: () => const PageLoadingShimmer.cart(),
              error: (_, _) => Center(
                child: IconButton(
                  onPressed: () =>
                      ref.read(remoteCartProvider.notifier).refresh(),
                  icon: Icon(Icons.refresh_rounded, color: palette.title),
                ),
              ),
              data: (cart) {
                final items = cart?.items ?? const [];

                if (items.isEmpty) {
                  _itemCount = 0;
                  _cartExtent = null;
                  return const _EmptyCartContent();
                }

                _holdScrollIfCartGrew(items.length);

                return CustomScrollView(
                  controller: _scrollController,
                  primary: false,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        key: _cartItemsKey,
                        padding: const EdgeInsets.only(top: 16),
                        child: Column(
                          children: [
                            for (var index = 0; index < items.length; index++) ...[
                              if (index > 0) const SizedBox(height: 12),
                              RemoteCartItemCard(
                                key: ValueKey(items[index].id),
                                item: items[index],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    RecommendedProductsSliver(
                      excludeIds: {
                        for (final item in items) '${item.productId}',
                      },
                      topPadding: 32,
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  ],
                );
              },
            ),
          ),
          remoteCart.maybeWhen(
            data: (cart) {
              final items = cart?.items ?? const [];
              if (items.isEmpty) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: EdgeInsets.fromLTRB(
                  RemoteCartItemCard.contentScreenInset,
                  12,
                  RemoteCartItemCard.contentScreenInset,
                  MainBottomNav.overlayExtent(context) + 12,
                ),
                child: _CartCheckoutBar(
                  total: cart!.totals.grandTotal.amountValue,
                  originalTotal: cart.totals.subtotal.amountValue,
                  itemCount: cart.quantityCount,
                  onPressed: () async {
                    final allowed = await requireCartAuth(context, ref);
                    if (!allowed || !context.mounted) return;
                    context.push(RouteNames.checkout);
                  },
                ),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _ClearCartButton extends StatelessWidget {
  const _ClearCartButton({required this.enabled, required this.onTap});

  static const _size = 40.0;
  static const _iconSize = 18.0;
  static const _iconColor = Color(0xFFE53935);

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: CircleWidgetSurface(
        width: _size,
        height: _size,
        variant: CircleWidgetVariant.glass,
        enabled: enabled,
        onTap: enabled ? onTap : null,
        child: SvgPicture.asset(
          ResIcons.trash,
          width: _iconSize,
          height: _iconSize,
          colorFilter: const ColorFilter.mode(_iconColor, BlendMode.srcIn),
        ),
      ),
    );
  }
}

class _CartCheckoutBar extends StatelessWidget {
  const _CartCheckoutBar({
    required this.total,
    required this.originalTotal,
    required this.itemCount,
    required this.onPressed,
  });

  final int total;
  final int originalTotal;
  final int itemCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? AppColors.black : AppColors.white;
    final countColor = labelColor.withValues(alpha: 0.72);

    final showDiscount = originalTotal > total;
    final struckColor = context.palette.subtitle;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showDiscount) ...[
                Text(
                  CartItemCard.formatPrice(originalTotal),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: CartScreen._textHeightBehavior,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    height: 1.1,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: struckColor,
                    color: struckColor,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                '${CartItemCard.formatPrice(total)} UZS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: CartScreen._textHeightBehavior,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  color: context.palette.price,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppPrimaryButton(
            onPressed: onPressed,
            height: 56,
            radius: 24,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'cart.checkout_action'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                    color: labelColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'cart.item_count'.tr(namedArgs: {'count': '$itemCount'}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    height: 1.1,
                    color: countColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyCartContent extends StatelessWidget {
  const _EmptyCartContent();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      primary: false,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(top: 40),
          sliver: SliverToBoxAdapter(
            child: EmptyStateView(
              iconAsset: ResIcons.homeCart,
              title: 'cart.empty_title'.tr(),
              subtitle: 'cart.empty_subtitle'.tr(),
              actionLabel: 'home.nav_catalog'.tr(),
              onAction: () => context.go(RouteNames.catalog),
            ),
          ),
        ),
        const RecommendedProductsSliver(topPadding: 40),
        SliverToBoxAdapter(
          child: SizedBox(height: MainBottomNav.overlayExtent(context)),
        ),
      ],
    );
  }
}
