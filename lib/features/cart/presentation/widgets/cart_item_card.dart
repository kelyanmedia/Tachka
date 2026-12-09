import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../home/presentation/widgets/product_image_backdrop.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import 'cart_remove_confirm_dialog.dart';
import '../../../../app/theme/app_palette.dart';

class CartItemCard extends ConsumerWidget {
  const CartItemCard({
    super.key,
    required this.item,
  });

  final CartItem item;

  static const _cardPadding = 8.0;
  static const _contentGap = 16.0;
  static const _cardRadius = 24.0;
  static const _imageRadius = 16.0;
  static const _horizontalInset = 16.0;
  static const _minCardHeight = 120.0;
  static const _designCardHeight = 159.0;
  static const _designImageSize = _designCardHeight - _cardPadding * 2;
  static const _minImageSize = _minCardHeight - _cardPadding * 2;
  static const _controlsMinWidth = 108.0;
  static const _cardBackground = Color(0xFFFFFFFF);
  static const _priceColor = Color(0xFFC09360);
  static const _removeColor = Color(0xFF838B9C);

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static String formatPrice(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(text[i]);
    }
    return buffer.toString();
  }

  double _resolveImageSide(double screenWidth) {
    final cardInnerWidth =
        screenWidth - _horizontalInset * 2 - _cardPadding * 2;
    final maxFromWidth = cardInnerWidth - _contentGap - _controlsMinWidth;
    if (maxFromWidth < _minImageSize) {
      return _minImageSize;
    }
    return _designImageSize.clamp(_minImageSize, maxFromWidth);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final imageSide = _resolveImageSide(MediaQuery.sizeOf(context).width);
    final controlBg = isDark ? palette.chipBackground : palette.surfaceMuted;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: _minCardHeight),
      margin: const EdgeInsets.symmetric(horizontal: _horizontalInset),
      padding: const EdgeInsets.all(_cardPadding),
      decoration: BoxDecoration(
        color: isDark ? palette.background : _cardBackground,
        borderRadius: BorderRadius.circular(_cardRadius),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: palette.title.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(_imageRadius),
            child: SizedBox(
              width: imageSide,
              height: imageSide,
              child: ProductImageBackdrop(
                // Figma cart card — white image well in dark mode.
                backgroundColor: Colors.white,
                logoSize: imageSide * 0.55,
                child: Image.asset(
                  item.imagePath,
                  width: imageSide,
                  height: imageSide,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          const SizedBox(width: _contentGap),
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: imageSide),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.title} ${item.subtitle}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                      height: 1.2,
                      color: palette.title,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'cart.volume'.tr(
                      namedArgs: {
                        'volume': '${item.volumeMl}',
                        'unit': 'home.ml'.tr(),
                      },
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0,
                      height: 1.2,
                      color: isDark
                          ? const Color(0xFF999999)
                          : palette.subtitle,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${formatPrice(item.unitPrice)} UZS',
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                      height: 1,
                      color: isDark ? palette.price : _priceColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: imageSide,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _QuantitySelector(
                  quantity: item.quantity,
                  onDecrement: () => updateCartItemQuantity(
                    ref,
                    item.id,
                    item.quantity - 1,
                  ),
                  onIncrement: () => updateCartItemQuantity(
                    ref,
                    item.id,
                    item.quantity + 1,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () async {
                    final confirmed = await CartRemoveConfirmDialog.show(
                      context,
                    );
                    if (confirmed == true) {
                      removeCartItem(ref, item.id);
                    }
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'cart.remove'.tr(),
                        textHeightBehavior: _textHeightBehavior,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0,
                          height: 1,
                          color: _removeColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: controlBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          ResIcons.trash,
                          width: 14,
                          height: 14,
                          colorFilter: ColorFilter.mode(
                            isDark
                                ? const Color(0xFFE53935)
                                : _removeColor,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  const _QuantitySelector({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controlColor = isDark ? Colors.white : palette.title;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Colors.transparent : palette.surface,
        border: Border.all(
          color: isDark
              ? const Color(0x66FFFFFF)
              : const Color(0x30A1988F),
        ),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QuantityButton(
            icon: Icons.remove,
            color: controlColor,
            onTap: onDecrement,
          ),
          SizedBox(
            width: 32,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              textHeightBehavior: _textHeightBehavior,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: controlColor,
              ),
            ),
          ),
          _QuantityButton(
            icon: Icons.add,
            color: controlColor,
            onTap: onIncrement,
          ),
        ],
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

  static const size = 23.0;
  static const background = Color(0xFFF5F5F5);

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isDark ? Colors.transparent : background,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 12, color: color),
      ),
    );
  }
}
