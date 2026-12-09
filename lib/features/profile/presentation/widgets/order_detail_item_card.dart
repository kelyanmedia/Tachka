import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/images/network_image_cache.dart';
import '../../../cart/presentation/widgets/cart_item_card.dart';
import '../../../home/presentation/widgets/product_image_backdrop.dart';
import '../models/order_line_item.dart';

class OrderDetailItemCard extends StatelessWidget {
  const OrderDetailItemCard({
    super.key,
    required this.item,
  });

  final OrderLineItem item;

  static const cardRadius = 24.0;
  static const cardPadding = 8.0;
  static const cardMinHeight = 120.0;
  static const contentGap = 16.0;
  static const imageRadius = 12.0;

  static double get imageSize => cardMinHeight - cardPadding * 2;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = palette.title;
    final subtitleColor = isDark ? palette.body : AppColors.grey500;

    final volumeLabel = item.subtitle.trim().isNotEmpty
        ? item.subtitle.trim()
        : (item.volumeMl > 0
            ? 'orders.volume'.tr(namedArgs: {
                'volume': '${item.volumeMl}',
                'unit': 'home.ml'.tr(),
              })
            : '');
    final quantityLabel = 'orders.quantity'.tr(namedArgs: {
      'count': '${item.quantity}',
    });
    final priceLabel = '${CartItemCard.formatPrice(item.lineTotal)} UZS';

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: cardMinHeight),
      padding: const EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: isDark ? palette.surface : AppColors.white,
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(imageRadius),
            child: SizedBox(
              width: imageSize,
              height: imageSize,
              child: ProductImageBackdrop(
                logoSize: imageSize * 0.55,
                child: _buildImage(context, imageSize),
              ),
            ),
          ),
          const SizedBox(width: contentGap),
          Expanded(
            child: SizedBox(
              height: imageSize,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: AppTextStyles.body2.copyWith(
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  if (volumeLabel.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      volumeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: _textHeightBehavior,
                      style: AppTextStyles.body2.copyWith(
                        color: subtitleColor,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    quantityLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: AppTextStyles.body2.copyWith(
                      color: subtitleColor,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    priceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: AppTextStyles.h7.copyWith(
                      height: 1.2,
                      color: AppColors.brand100,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(BuildContext context, double size) {
    final path = item.imagePath;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: path,
        width: size,
        height: size,
        fit: BoxFit.contain,
        memCacheWidth: NetworkImageCache.pixels(context, size),
        maxWidthDiskCache: NetworkImageCache.pixels(context, size),
        placeholder: (_, _) => const SizedBox.shrink(),
        errorWidget: (_, _, _) => const SizedBox.shrink(),
      );
    }

    if (path.isEmpty) {
      return const SizedBox.shrink();
    }

    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
  }
}
