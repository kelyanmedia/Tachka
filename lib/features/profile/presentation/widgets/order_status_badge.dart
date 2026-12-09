import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../models/order.dart';

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({
    super.key,
    required this.label,
    required this.status,
  });

  final String label;
  final OrderStatus status;

  static const radius = 16.0;
  static const padding = 8.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static ({Color background, Color foreground}) colorsFor(
    OrderStatus status, {
    required bool isDark,
  }) {
    return switch (status) {
      OrderStatus.delivered => (
          background:
              isDark ? const Color(0xFF1A3324) : AppColors.success100,
          foreground: AppColors.success200,
        ),
      OrderStatus.cancelled => (
          background:
              isDark ? const Color(0xFF3A2020) : const Color(0xFFFCE8E8),
          foreground: AppColors.error,
        ),
      OrderStatus.inProgress => (
          background: isDark ? AppColors.grey900 : AppColors.grey100,
          foreground: isDark ? AppColors.grey400 : AppColors.grey700,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = colorsFor(status, isDark: isDark);

    return Container(
      padding: const EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        label,
        textHeightBehavior: _textHeightBehavior,
        style: AppTextStyles.captionS.copyWith(
          color: colors.foreground,
        ),
      ),
    );
  }
}
