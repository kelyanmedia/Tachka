import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/images/network_image_cache.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../wishlist/presentation/widgets/product_favorite_button.dart';
import '../models/home_models.dart';
import 'product_card_cart_control.dart';
import 'product_detail_sheet.dart';
import 'product_image_backdrop.dart';
import '../utils/home_image_brightness.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';

enum HomeProductCardStyle { standard, store }

class HomeProductCard extends StatelessWidget {
  HomeProductCard({
    Key? key,
    required this.product,
    this.expanded = false,
    this.style = HomeProductCardStyle.standard,
  }) : super(key: key ?? ValueKey<String>('product-card-${product.id}'));

  final HomeProductItem product;
  final bool expanded;
  final HomeProductCardStyle style;

  static const width = 170.0;
  static const imageWidth = 170.0;
  static const imageHeight = 192.0;
  static const imageBorderRadius = 15.0;
  static const contentGap = 10.0;
  static const priceRowHeight = 20.0;
  static const addButtonSize = 40.0;
  static const addButtonRadius = 16.0;
  static const addButtonPadding = 4.0;
  static const titleRowHeight = 42.0;
  static const actionRowHeight = titleRowHeight;
  static const totalHeight = imageHeight +
      contentGap +
      priceRowHeight +
      contentGap +
      actionRowHeight;

  static const _priceStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 16 * -0.02,
    color: AppColors.brand100,
  );

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  bool _isNetworkImage(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  Widget _buildProductImage(
    BuildContext context,
    String path, {
    List<String> fallbacks = const [],
  }) {
    if (_isNetworkImage(path)) {
      // Decode the original file — resizing into the disk cache made the same
      // thumbnail render as a different crop on some phones.
      // Cover fills the whole image well. Contain left grey bands above and
      // below most photos, which looked like the picture was cut off.
      final cacheWidth = NetworkImageCache.pixels(
        context,
        HomeProductCard.imageWidth,
        cap: 960,
      );
      return CachedNetworkImage(
        imageUrl: path,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        width: double.infinity,
        height: double.infinity,
        memCacheWidth: cacheWidth,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        placeholder: (_, _) => const SizedBox.shrink(),
        errorWidget: (_, _, _) {
          if (fallbacks.isEmpty) return const SizedBox.shrink();
          return _buildProductImage(
            context,
            fallbacks.first,
            fallbacks: fallbacks.sublist(1),
          );
        },
      );
    }

    return Image.asset(
      path,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) {
        if (fallbacks.isEmpty) return const SizedBox.shrink();
        return _buildProductImage(
          context,
          fallbacks.first,
          fallbacks: fallbacks.sublist(1),
        );
      },
    );
  }

  String _formatPrice(int value) {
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

  String _productLabel() {
    final title = product.title.trim();
    final subtitle = product.subtitle.trim();
    if (title.isEmpty) return subtitle;
    if (subtitle.isEmpty) return title;
    return '$title $subtitle';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final images = product.imagePaths
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toList(growable: false);
    final imagePath = images.firstOrNull;
    final imageFallbacks = images.length > 1 ? images.sublist(1) : const <String>[];
    final hasImage = imagePath != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final imageBackgroundColor = isDark ? palette.surface : Colors.white;
    // Product photos sit on a white field, so a white heart disappears.
    // The empty placeholder is dark, so the heart stays white there.
    final likeOutlineColor = hasImage
        ? AppColors.grey1000
        : (isDark ? AppColors.white : ProductFavoriteButton.mutedOutline);

    final cardWidth = expanded ? double.infinity : HomeProductCard.width;
    final cardHeight = expanded ? null : HomeProductCard.totalHeight;
    final priceStyle = style == HomeProductCardStyle.store
        ? _priceStyle.copyWith(color: palette.title, fontSize: 15)
        : _priceStyle;
    final titleStyle = style == HomeProductCardStyle.store
        ? AppTextStyles.body2.copyWith(color: AppColors.grey600, fontSize: 13)
        : AppTextStyles.body2.copyWith(color: palette.title);

    final imageFace = Stack(
      fit: StackFit.expand,
      children: [
        ProductImageBackdrop(
          backgroundColor: imageBackgroundColor,
          logoSize: 80,
          child: hasImage
              ? _buildProductImage(
                  context,
                  imagePath,
                  fallbacks: imageFallbacks,
                )
              : const SizedBox.shrink(),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: _CardFavoriteButton(
            product: product,
            imagePath: imagePath,
            isOnDarkBackground: isDark,
            fallbackOutline: likeOutlineColor,
          ),
        ),
      ],
    );

    final image = ClipRRect(
      borderRadius: BorderRadius.circular(imageBorderRadius),
      child: style == HomeProductCardStyle.store || expanded
          ? imageFace
          : SizedBox(
              width: cardWidth,
              height: imageHeight,
              child: imageFace,
            ),
    );

    final priceRow = SizedBox(
      height: priceRowHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              '${_formatPrice(product.price)} UZS',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: _textHeightBehavior,
              style: priceStyle,
            ),
          ),
          if (product.oldPrice > product.price) ...[
            const SizedBox(width: 6),
            Text(
              _formatPrice(product.oldPrice),
              textHeightBehavior: _textHeightBehavior,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.24,
                height: 1,
                decoration: TextDecoration.lineThrough,
                decorationColor: isDark
                    ? const Color(0xFFA2A2A2)
                    : palette.subtitle,
                color: isDark ? const Color(0xFFA2A2A2) : palette.subtitle,
              ),
            ),
          ],
        ],
      ),
    );

    final action = ProductCardCartControl(
      product: product,
      roundAdd: style == HomeProductCardStyle.store,
      title: Text(
        _productLabel(),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textHeightBehavior: _textHeightBehavior,
        style: titleStyle,
      ),
    );

    if (style == HomeProductCardStyle.store) {
      return GestureDetector(
        onTap: () => ProductDetailSheet.show(product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: image),
            const SizedBox(height: 8),
            priceRow,
            const SizedBox(height: 6),
            action,
          ],
        ),
      );
    }

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (expanded) Expanded(child: image) else image,
        const SizedBox(height: contentGap),
        priceRow,
        const SizedBox(height: contentGap),
        SizedBox(height: actionRowHeight, child: action),
      ],
    );

    return GestureDetector(
      onTap: () => ProductDetailSheet.show(product),
      child: expanded
          ? column
          : SizedBox(
              width: cardWidth,
              height: cardHeight,
              child: column,
            ),
    );
  }
}

/// Heart on the card photo. The empty (not liked) outline follows the photo
/// under it: white on a dark corner, black on a light one.
class _CardFavoriteButton extends StatefulWidget {
  const _CardFavoriteButton({
    required this.product,
    required this.imagePath,
    required this.isOnDarkBackground,
    required this.fallbackOutline,
  });

  final HomeProductItem product;
  final String? imagePath;
  final bool isOnDarkBackground;
  final Color fallbackOutline;

  @override
  State<_CardFavoriteButton> createState() => _CardFavoriteButtonState();
}

class _CardFavoriteButtonState extends State<_CardFavoriteButton> {
  bool? _cornerIsDark;

  @override
  void initState() {
    super.initState();
    _probe();
  }

  @override
  void didUpdateWidget(covariant _CardFavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) _probe();
  }

  void _probe() {
    final path = widget.imagePath;
    if (path == null || path.isEmpty) {
      _cornerIsDark = null;
      return;
    }
    if (HomeImageBrightness.hasTopRight(path)) {
      _cornerIsDark = HomeImageBrightness.cachedTopRight(path);
      return;
    }
    _cornerIsDark = null;
    HomeImageBrightness.isTopRightDark(path).then((value) {
      if (!mounted || widget.imagePath != path) return;
      setState(() => _cornerIsDark = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final outline = switch (_cornerIsDark) {
      true => AppColors.white,
      false => AppColors.grey1000,
      null => widget.fallbackOutline,
    };
    return ProductFavoriteButton(
      product: widget.product,
      isOnDarkBackground: widget.isOnDarkBackground,
      outlineColor: outline,
      size: 20,
    );
  }
}
