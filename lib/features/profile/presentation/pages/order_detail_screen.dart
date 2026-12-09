import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../orders/presentation/actions/repeat_order_action.dart';
import '../models/order.dart';
import '../providers/order_detail_provider.dart';
import '../widgets/order_detail_item_card.dart';
import '../widgets/order_review_sheet.dart';
import '../widgets/order_status_badge.dart';
import '../../../../core/widgets/figma_effect100_surface.dart';
import '../../../auth/presentation/theme/auth_theme.dart';
import '../../../../app/theme/app_primary_button.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  static const horizontalPadding = 16.0;
  static const headerToListGap = 16.0;
  static const bottomPanelTopRadius = 40.0;
  static const bottomPanelPadding = 16.0;
  static const buttonGap = 8.0;
  static const buttonHeight = 56.0;
  static const actionButtonRadius = 24.0;
  static const actionButtonPaddingH = 16.0;
  static const actionButtonPaddingV = 10.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  String _statusLabel(Order order) {
    final apiLabel = order.statusLabel?.trim();
    if (apiLabel != null && apiLabel.isNotEmpty) {
      return apiLabel;
    }

    return switch (order.status) {
      OrderStatus.delivered => 'orders.status_delivered'.tr(),
      OrderStatus.cancelled => 'orders.status_cancelled'.tr(),
      OrderStatus.inProgress => 'orders.status_in_progress'.tr(),
    };
  }

  Color _pageBackground(AppPalette palette, bool isDark) {
    return isDark ? Colors.transparent : AppColors.grey100;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBackground = _pageBackground(palette, isDark);
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return orderAsync.when(
      loading: () => Scaffold(
        backgroundColor: pageBackground,
        body: const PageLoadingShimmer.article(),
      ),
      error: (error, _) => Scaffold(
        backgroundColor: pageBackground,
        body: Center(
          child: Text(
            'orders.not_found'.tr(),
            style: TextStyle(color: palette.title),
          ),
        ),
      ),
      data: (order) {
        if (order == null) {
          return Scaffold(
            backgroundColor: pageBackground,
            body: Center(
              child: Text(
                'orders.not_found'.tr(),
                style: TextStyle(color: palette.title),
              ),
            ),
          );
        }

        return _buildContent(
          context: context,
          ref: ref,
          order: order,
          topPadding: topPadding,
          bottomPadding: bottomPadding,
          palette: palette,
          isDark: isDark,
          pageBackground: pageBackground,
        );
      },
    );
  }

  Widget _buildContent({
    required BuildContext context,
    required WidgetRef ref,
    required Order order,
    required double topPadding,
    required double bottomPadding,
    required AppPalette palette,
    required bool isDark,
    required Color pageBackground,
  }) {
    final reviewItem = order.items.isEmpty
        ? null
        : order.items.firstWhere(
            (item) => item.productSlug != null && item.productSlug!.isNotEmpty,
            orElse: () => order.items.first,
          );
    final reviewProductSlug = reviewItem?.productSlug ?? '';
    final title = 'orders.order_number'.tr(
      namedArgs: {'number': order.displayNumber},
    );

    return Scaffold(
      backgroundColor: pageBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(4, topPadding + 4, 16, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppBackButton(
                  onPressed: () => context.pop(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: AppTextStyles.h6.copyWith(
                      height: 1,
                      letterSpacing: 0,
                      color: palette.title,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OrderStatusBadge(
                  label: _statusLabel(order),
                  status: order.status,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                horizontalPadding,
                headerToListGap,
                horizontalPadding,
                24,
              ),
              itemCount: order.items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                return OrderDetailItemCard(item: order.items[index]);
              },
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: isDark ? palette.surface : AppColors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(bottomPanelTopRadius),
                topRight: Radius.circular(bottomPanelTopRadius),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                bottomPanelPadding,
                bottomPanelPadding,
                bottomPanelPadding,
                bottomPadding + bottomPanelPadding,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SizedBox(
                          height: buttonHeight,
                          child: TapArea(
                            onTap: () {
                              OrderReviewSheet.show(
                                context: context,
                                ref: ref,
                                orderNumber: order.number,
                                item: reviewItem,
                                productSlug: reviewProductSlug,
                                productTitle: reviewItem?.title,
                              );
                            },
                            borderRadius: BorderRadius.circular(
                              actionButtonRadius,
                            ),
                            child: FigmaEffect100Surface(
                              borderRadius: BorderRadius.circular(
                                actionButtonRadius,
                              ),
                              fill: isDark
                                  ? FigmaEffect100.darkFill
                                  : FigmaEffect100.lightFill,
                              gradient: isDark
                                  ? null
                                  : AuthTheme.commonEffectGradient(
                                      width: constraints.maxWidth,
                                      height: buttonHeight,
                                    ),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  actionButtonPaddingH,
                                  actionButtonPaddingV,
                                  actionButtonPaddingH,
                                  actionButtonPaddingV,
                                ),
                                child: Center(
                                  child: Text(
                                    'orders.leave_review'.tr(),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textHeightBehavior: _textHeightBehavior,
                                    style: AppTextStyles.buttonS.copyWith(
                                      color: isDark
                                          ? palette.title
                                          : AppColors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: buttonGap),
                  Expanded(
                    child: SizedBox(
                      height: buttonHeight,
                      child: AppPrimaryButton(
                        label: 'orders.repeat_order'.tr(),
                        onPressed: () =>
                            repeatOrderToCart(context, ref, order),
                        height: buttonHeight,
                        radius: actionButtonRadius,
                        fontSize: 16,
                        padding: const EdgeInsets.fromLTRB(
                          actionButtonPaddingH,
                          actionButtonPaddingV,
                          actionButtonPaddingH,
                          actionButtonPaddingV,
                        ),
                        backgroundColor:
                            isDark ? null : AppColors.brand100,
                        foregroundColor: isDark ? null : AppColors.white,
                      ),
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
}
