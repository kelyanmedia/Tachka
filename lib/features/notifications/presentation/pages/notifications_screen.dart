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
import '../../models/app_notification.dart';
import '../../providers/notifications_provider.dart';
import '../widgets/notification_card.dart';
import '../widgets/notification_filter_chip.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static const horizontalPadding = 16.0;
  static const headerToChipsGap = 16.0;
  static const chipsToListGap = 16.0;
  static const cardSpacing = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static const _filters = [
    NotificationFilter.all,
    NotificationFilter.orderStatus,
    NotificationFilter.promotions,
  ];

  String _filterLabel(NotificationFilter filter) {
    return switch (filter) {
      NotificationFilter.all => 'notifications.filter_all'.tr(),
      NotificationFilter.orderStatus => 'notifications.filter_orders'.tr(),
      NotificationFilter.promotions => 'notifications.filter_promotions'.tr(),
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
    final selectedFilter = ref.watch(notificationFilterProvider);
    final notificationsAsync = ref.watch(filteredNotificationsProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider).maybeWhen(
          data: (count) => count,
          orElse: () => 0,
        );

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
                        'notifications.title'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior: _textHeightBehavior,
                        style: AppTextStyles.h4.copyWith(
                          color: palette.title,
                        ),
                      ),
                    ),
                    if (unreadCount > 0)
                      TapArea(
                        onTap: () => markAllNotificationsAsRead(ref),
                        child: Text(
                          'notifications.mark_all_read'.tr(),
                          textHeightBehavior: _textHeightBehavior,
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w500,
                            color: isDark ? palette.accent : AppColors.brand100,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: headerToChipsGap),
                SizedBox(
                  height: NotificationFilterChip.height,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var index = 0;
                            index < _filters.length;
                            index++) ...[
                          if (index > 0)
                            const SizedBox(
                              width: NotificationFilterChip.chipGap,
                            ),
                          NotificationFilterChip(
                            label: _filterLabel(_filters[index]),
                            isSelected: selectedFilter == _filters[index],
                            onTap: () {
                              ref
                                  .read(notificationFilterProvider.notifier)
                                  .state = _filters[index];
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
            child: notificationsAsync.when(
              loading: () => const PageLoadingShimmer.list(
                itemHeight: 120,
                separator: 16,
              ),
              error: (_, __) => Center(
                child: IconButton(
                  onPressed: () => ref.invalidate(notificationsProvider),
                  icon: Icon(
                    Icons.refresh_rounded,
                    color: palette.title,
                  ),
                ),
              ),
              data: (notifications) {
                if (notifications.isEmpty) {
                  return Center(
                    child: Text(
                      'notifications.empty'.tr(),
                      textHeightBehavior: _textHeightBehavior,
                      style: AppTextStyles.body1.copyWith(
                        color: isDark ? palette.body : AppColors.grey500,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    bottomPadding + 24,
                  ),
                  itemCount: notifications.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: cardSpacing),
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return NotificationCard(
                      notification: notification,
                      onTap: notification.isRead
                          ? null
                          : () => markNotificationAsRead(ref, notification.id),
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
