import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../models/order.dart';
import '../providers/orders_provider.dart';
import '../widgets/order_card.dart';
import '../widgets/order_filter_chip.dart';

class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  static const horizontalPadding = 16.0;
  static const headerToContentGap = 16.0;
  static const listTopGap = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static const _filters = [
    OrderFilter.all,
    OrderFilter.delivered,
    OrderFilter.cancelled,
  ];

  String _filterLabel(OrderFilter filter) {
    return switch (filter) {
      OrderFilter.all => 'orders.filter_all'.tr(),
      OrderFilter.delivered => 'orders.filter_delivered'.tr(),
      OrderFilter.cancelled => 'orders.filter_cancelled'.tr(),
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
    final selectedFilter = ref.watch(orderFilterProvider);
    final ordersAsync = ref.watch(filteredOrdersProvider);

    return Scaffold(
      backgroundColor: pageBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(4, topPadding + 4, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppBackButton(
                      onPressed: () => context.pop(),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'profile.my_orders'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior: _textHeightBehavior,
                        style: AppTextStyles.h4.copyWith(
                          color: palette.title,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: headerToContentGap),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var index = 0; index < _filters.length; index++) ...[
                          if (index > 0)
                            const SizedBox(width: OrderFilterChip.chipGap),
                          OrderFilterChip(
                            label: _filterLabel(_filters[index]),
                            isSelected: selectedFilter == _filters[index],
                            onTap: () {
                              ref.read(orderFilterProvider.notifier).state =
                                  _filters[index];
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ordersAsync.when(
              loading: () => const PageLoadingShimmer.list(),
              error: (_, _) => Center(
                child: IconButton(
                  onPressed: () => ref.invalidate(ordersProvider),
                  icon: Icon(
                    Icons.refresh_rounded,
                    color: palette.title,
                  ),
                ),
              ),
              data: (orders) {
                if (orders.isEmpty) {
                  return Center(
                    child: Text(
                      'orders.empty'.tr(),
                      textHeightBehavior: _textHeightBehavior,
                      style: AppTextStyles.body1.copyWith(
                        color: palette.subtitle,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    listTopGap,
                    horizontalPadding,
                    bottomPadding + 24,
                  ),
                  itemCount: orders.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return OrderCard(
                      order: order,
                      onTap: () {
                        final path = order.isFinished
                            ? RouteNames.orderDetailPath(order.id)
                            : RouteNames.orderTrackingPath(order.id);
                        context.push(path);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
