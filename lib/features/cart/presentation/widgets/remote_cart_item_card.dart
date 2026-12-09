import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../../core/network/api_exception.dart';
import '../../../auth/presentation/widgets/circle_widget_surface.dart';
import '../../../home/presentation/widgets/product_image_backdrop.dart';
import '../../data/models/cart_totals.dart';
import '../../data/models/remote_cart_item.dart';
import '../actions/open_cart_product.dart';
import '../providers/cart_provider.dart';
import '../providers/remote_cart_provider.dart';
import 'cart_item_card.dart';
import 'cart_remove_confirm_dialog.dart';

class RemoteCartItemCard extends ConsumerStatefulWidget {
  const RemoteCartItemCard({
    super.key,
    required this.item,
  });

  final RemoteCartItem item;

  /// Screen inset of the image and the delete control.
  static const contentScreenInset = 24.0;

  @override
  ConsumerState<RemoteCartItemCard> createState() => _RemoteCartItemCardState();
}

class _RemoteCartItemCardState extends ConsumerState<RemoteCartItemCard>
    with SingleTickerProviderStateMixin {
  static const _cardRadius = 24.0;
  static const _horizontalInset = 16.0;
  static const _contentPadding = 8.0;
  static const _contentBlockGap = 10.0;
  static const _contentGap = 16.0;
  static const _designCardHeight = 159.0;
  static const _designImageWidth = 110.0;
  static const _designContentHeight = 143.0;
  static const _imageRadius = 16.0;
  static const _cardBackground = Color(0xFFFFFFFF);
  static const _priceColor = Color(0xFFC09360);
  static const _swipeDeleteColor = Color(0xFFE53935);
  static const _swipeMaxScreenFraction = 0.25;
  static const _swipeOpenFraction = 0.5;
  static const _swipeFlingVelocity = 600.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  bool _isUpdating = false;
  late final AnimationController _swipeController;

  RemoteCartItem get item => widget.item;

  @override
  void initState() {
    super.initState();
    _swipeController = AnimationController.unbounded(vsync: this);
  }

  @override
  void dispose() {
    _swipeController.dispose();
    super.dispose();
  }

  double _swipeMaxExtent(BuildContext context) {
    return MediaQuery.sizeOf(context).width * _swipeMaxScreenFraction;
  }

  Future<void> _setQuantity(int quantity) async {
    if (_isUpdating || quantity == item.quantity) {
      return;
    }

    setState(() => _isUpdating = true);

    try {
      await updateRemoteCartItemQuantity(
        ref,
        itemId: item.id,
        quantity: quantity,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  Future<void> _confirmRemove() async {
    final confirmed = await CartRemoveConfirmDialog.show(context);
    if (confirmed != true || !mounted || _isUpdating) {
      return;
    }

    await _removeItem();
  }

  Future<void> _animateSwipeTo(double target) {
    return _swipeController.animateTo(
      target,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    );
  }

  void _onSwipeUpdate(DragUpdateDetails details) {
    if (_isUpdating) return;
    final maxExtent = _swipeMaxExtent(context);
    final next = (_swipeController.value - details.delta.dx).clamp(
      0.0,
      maxExtent,
    );
    _swipeController.value = next;
  }

  Future<void> _onSwipeEnd(DragEndDetails details) async {
    if (_isUpdating) {
      await _animateSwipeTo(0);
      return;
    }

    final maxExtent = _swipeMaxExtent(context);
    final velocity = details.velocity.pixelsPerSecond.dx;
    final shouldOpen = _swipeController.value >= maxExtent * _swipeOpenFraction ||
        velocity <= -_swipeFlingVelocity;

    if (!shouldOpen) {
      await _animateSwipeTo(0);
      return;
    }

    await _animateSwipeTo(maxExtent);
    if (!mounted || _isUpdating) return;

    final confirmed = await CartRemoveConfirmDialog.show(context);
    if (confirmed == true && mounted && !_isUpdating) {
      unawaited(_removeItem(showBusy: false));
      return;
    }

    if (mounted) {
      await _animateSwipeTo(0);
    }
  }

  void _onSwipeCancel() {
    if (_swipeController.value == 0) return;
    unawaited(_animateSwipeTo(0));
  }

  Future<void> _openProduct() async {
    if (_isUpdating) return;
    if (_swipeController.value > 0) {
      await _animateSwipeTo(0);
      return;
    }
    await openCartProductDetail(ref, item);
  }

  Future<void> _removeItem({bool showBusy = true}) async {
    if (showBusy && mounted) {
      setState(() => _isUpdating = true);
    }

    try {
      await removeRemoteCartItem(ref, itemId: item.id);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
    } finally {
      if (showBusy && mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  Widget _buildProductImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_imageRadius),
      child: SizedBox(
        width: _designImageWidth,
        child: ProductImageBackdrop(
          // Figma cart card — white image well in dark mode.
          backgroundColor: Colors.white,
          child: item.imageUrl.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: item.imageUrl,
                  width: _designImageWidth,
                  height: _designContentHeight,
                  fit: BoxFit.cover,
                  memCacheWidth: NetworkImageCache.pixels(
                    context,
                    _designImageWidth,
                  ),
                  memCacheHeight: NetworkImageCache.pixels(
                    context,
                    _designContentHeight,
                  ),
                  maxWidthDiskCache: NetworkImageCache.pixels(
                    context,
                    _designImageWidth,
                  ),
                  errorWidget: (_, _, _) => const SizedBox.shrink(),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildVolumeLabel(Color mutedColor) {
    final volume = item.volume.trim();
    if (volume.isEmpty) {
      return const SizedBox.shrink();
    }

    return Text(
      '${'home.volume'.tr()}: $volume',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textHeightBehavior: _textHeightBehavior,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.2,
        color: mutedColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final totals = ref.watch(remoteCartProvider).asData?.value?.totals;
    final cardColor = isDark ? palette.background : _cardBackground;

    final card = Container(
      width: double.infinity,
      height: _designCardHeight,
      margin: const EdgeInsets.symmetric(horizontal: _horizontalInset),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(_cardRadius),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: palette.title.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(_contentPadding),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProductImage(),
            const SizedBox(width: _contentGap),
            Expanded(
              child: SizedBox(
                height: _designContentHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: _textHeightBehavior,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                            height: 1.2,
                            color: palette.title,
                          ),
                        ),
                        if (item.volume.trim().isNotEmpty) ...[
                          const SizedBox(height: _contentBlockGap),
                          _buildVolumeLabel(
                            isDark ? const Color(0xFF999999) : palette.subtitle,
                          ),
                        ],
                        const SizedBox(height: _contentBlockGap),
                        _CartItemPrice(
                          item: item,
                          totals: totals,
                          priceColor: isDark ? palette.price : _priceColor,
                          struckColor: isDark
                              ? const Color(0xFFA2A2A2)
                              : palette.subtitle,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _QuantitySelector(
                          quantity: item.quantity,
                          isDisabled: _isUpdating,
                          onDecrement: () => _setQuantity(item.quantity - 1),
                          onIncrement: () => _setQuantity(item.quantity + 1),
                        ),
                        const Spacer(),
                        _DeleteButton(
                          isDisabled: _isUpdating,
                          onTap: _confirmRemove,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final tappable = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openProduct,
      child: card,
    );

    if (Theme.of(context).platform != TargetPlatform.iOS) {
      return tappable;
    }

    final maxExtent = _swipeMaxExtent(context);

    return GestureDetector(
      onHorizontalDragUpdate: _onSwipeUpdate,
      onHorizontalDragEnd: _onSwipeEnd,
      onHorizontalDragCancel: _onSwipeCancel,
      child: SizedBox(
        height: _designCardHeight,
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: _horizontalInset,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _swipeDeleteColor,
                    borderRadius: BorderRadius.circular(_cardRadius),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: SizedBox(
                      width: maxExtent,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            ResIcons.trash,
                            width: 20,
                            height: 20,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'cart.remove'.tr(),
                            textHeightBehavior: _textHeightBehavior,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _swipeController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(-_swipeController.value, 0),
                  child: child,
                );
              },
              child: tappable,
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemPrice extends StatelessWidget {
  const _CartItemPrice({
    required this.item,
    required this.totals,
    required this.priceColor,
    required this.struckColor,
  });

  final RemoteCartItem item;
  final CartTotals? totals;
  final Color priceColor;
  final Color struckColor;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  int get _originalUnit => item.unitPrice.amountValue;

  int get _saleUnit {
    final unit = _originalUnit;
    final quantity = item.quantity < 1 ? 1 : item.quantity;
    final line = item.lineTotal.amountValue;
    if (unit > 0 && line > 0 && line < unit * quantity) {
      return (line / quantity).round();
    }
    return totals?.priceAfterDiscount(unit) ?? unit;
  }

  @override
  Widget build(BuildContext context) {
    final sale = _saleUnit;
    final original = _originalUnit;
    final showDiscount = original > sale && sale > 0;
    final currency = item.unitPrice.currency.trim().isEmpty
        ? 'UZS'
        : item.unitPrice.currency.trim();
    final saleLabel = sale > 0
        ? '${CartItemCard.formatPrice(sale)} $currency'
        : (item.unitPrice.formatted.trim().isNotEmpty
            ? item.unitPrice.formatted
            : '${CartItemCard.formatPrice(original)} $currency');

    return Row(
      children: [
        Flexible(
          child: Text(
            saleLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: _textHeightBehavior,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 0,
              height: 1,
              color: priceColor,
            ),
          ),
        ),
        if (showDiscount) ...[
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              CartItemCard.formatPrice(original),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: _textHeightBehavior,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.24,
                height: 1,
                decoration: TextDecoration.lineThrough,
                decorationColor: struckColor,
                color: struckColor,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({
    required this.isDisabled,
    required this.onTap,
  });

  static const _size = 40.0;
  static const _iconSize = 18.0;
  static const _deleteIconColor = Color(0xFFE53935);

  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isDisabled ? 0.5 : 1,
      child: CircleWidgetSurface(
        width: _size,
        height: _size,
        variant: CircleWidgetVariant.glass,
        enabled: !isDisabled,
        onTap: isDisabled ? null : onTap,
        child: SvgPicture.asset(
          ResIcons.trash,
          width: _iconSize,
          height: _iconSize,
          colorFilter: const ColorFilter.mode(
            _deleteIconColor,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  const _QuantitySelector({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    this.isDisabled = false,
  });

  static const _width = 154.0;
  static const _height = 40.0;
  static const _radius = 100.0;
  static const _horizontalPadding = 8.0;
  static const _borderColorLight = Color(0xFFE6E6E6);
  /// Figma dark cart qty — thin light rim.
  static const _borderColorDark = Color(0x66FFFFFF);

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final bool isDisabled;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controlColor = isDark ? Colors.white : palette.title;

    return Opacity(
      opacity: isDisabled ? 0.6 : 1,
      child: Container(
        width: _width,
        height: _height,
        padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
        decoration: BoxDecoration(
          color: isDark ? Colors.transparent : Colors.white,
          border: Border.all(
            color: isDark ? _borderColorDark : _borderColorLight,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _QuantityButton(
              icon: Icons.remove,
              color: controlColor,
              onTap: isDisabled ? null : onDecrement,
            ),
            Text(
              '$quantity',
              textAlign: TextAlign.center,
              textHeightBehavior: _textHeightBehavior,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: controlColor,
              ),
            ),
            _QuantityButton(
              icon: Icons.add,
              color: controlColor,
              onTap: isDisabled ? null : onIncrement,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  static const _size = 24.0;

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: _size,
        height: _size,
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}
