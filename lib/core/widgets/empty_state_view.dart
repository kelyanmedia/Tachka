import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_palette.dart';
import '../../app/theme/app_primary_button.dart';

/// Empty screen block: icon badge, title, hint and a compact action button.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.iconAsset,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  final String iconAsset;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  static const _badgeSize = 96.0;
  static const _iconSize = 40.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _badgeSize,
            height: _badgeSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.brand100.withValues(alpha: isDark ? 0.16 : 0.12),
              border: Border.all(
                color: AppColors.brand100.withValues(alpha: 0.28),
              ),
            ),
            child: SvgPicture.asset(
              iconAsset,
              width: _iconSize,
              height: _iconSize,
              colorFilter: const ColorFilter.mode(
                AppColors.brand100,
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              height: 1.25,
              color: palette.title,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.35,
              color: palette.subtitle,
            ),
          ),
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 168),
            child: IntrinsicWidth(
              child: AppPrimaryButton(
                label: actionLabel,
                onPressed: onAction,
                fullWidth: false,
                height: 44,
                radius: 100,
                fontSize: 15,
                padding: const EdgeInsets.symmetric(horizontal: 32),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
