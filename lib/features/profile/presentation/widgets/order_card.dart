import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/tap_area.dart';
import '../widgets/order_status_badge.dart';
import '../../../cart/presentation/widgets/cart_item_card.dart';
import '../models/order.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    this.onTap,
  });

  final Order order;
  final VoidCallback? onTap;

  static const cardRadius = 16.0;
  static const cardPadding = 16.0;
  static const designHeight = 125.0;
  static const headerToFooterGap = 24.0;
  static const orderMetaGap = 4.0;
  static const deliveryToStatusGap = 8.0;
  static const priceToStatusGap = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  String _deliveryMethodLabel(Order order) {
    final fromApi = order.deliveryLabel?.trim() ?? '';
    if (fromApi.isNotEmpty) return fromApi;

    return switch (order.deliveryMethod) {
      OrderDeliveryMethod.pickup => 'checkout.delivery_pickup'.tr(),
      OrderDeliveryMethod.bts => 'checkout.delivery_bts'.tr(),
      OrderDeliveryMethod.yandex => 'checkout.delivery_yandex'.tr(),
      OrderDeliveryMethod.detailShop => 'checkout.delivery_detail_shop'.tr(),
      OrderDeliveryMethod.transasia => 'checkout.delivery_transasia'.tr(),
      OrderDeliveryMethod.emu => 'checkout.delivery_emu'.tr(),
      OrderDeliveryMethod.other => 'checkout.delivery_method'.tr(),
    };
  }

  String _statusLabel(Order order) {
    final apiLabel = order.statusLabel?.trim();
    if (apiLabel != null && apiLabel.isNotEmpty) {
      return apiLabel;
    }

    return switch (order.status) {
      OrderStatus.delivered => 'orders.status_delivered'.tr(),
      OrderStatus.cancelled => 'orders.status_cancelled'.tr(),
      OrderStatus.inProgress =>
        order.statusLabel ?? 'orders.status_in_progress'.tr(),
    };
  }

  Widget _statusBadge(String label, OrderStatus status) {
    return OrderStatusBadge(label: label, status: status);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final formattedDate = DateFormat('dd.MM.yyyy').format(order.date);
    final titleColor = palette.title;
    final subtitleColor = isDark ? palette.body : AppColors.grey500;
    final secondaryTextStyle = AppTextStyles.body2.copyWith(color: subtitleColor);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: designHeight),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(cardRadius),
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
      child: TapArea(
        onTap: onTap,
        color: isDark ? palette.surface : AppColors.white,
        borderRadius: BorderRadius.circular(cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'orders.order_number'.tr(
                  namedArgs: {'number': order.displayNumber},
                ),
                textHeightBehavior: _textHeightBehavior,
                style: AppTextStyles.h6.copyWith(
                  height: 1,
                  letterSpacing: 0,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: orderMetaGap),
              Text(
                'orders.order_date'.tr(
                  namedArgs: {'date': formattedDate},
                ),
                textHeightBehavior: _textHeightBehavior,
                style: secondaryTextStyle,
              ),
              const SizedBox(height: headerToFooterGap),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Spacer(),
                  Text(
                    '${CartItemCard.formatPrice(order.amount)} UZS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: AppTextStyles.h7.copyWith(
                      height: 1.2,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(width: priceToStatusGap),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _deliveryMethodLabel(order),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior: _textHeightBehavior,
                        style: secondaryTextStyle,
                      ),
                      const SizedBox(height: deliveryToStatusGap),
                      _statusBadge(_statusLabel(order), order.status),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
