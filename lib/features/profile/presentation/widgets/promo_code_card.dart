import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../cart/presentation/widgets/cart_item_card.dart';
import '../models/promo_code.dart';

class PromoCodeCard extends StatelessWidget {
  const PromoCodeCard({
    super.key,
    required this.promoCode,
    this.onTap,
  });

  final PromoCode promoCode;
  final VoidCallback? onTap;

  static const cardRadius = 24.0;
  static const cardPadding = 16.0;
  static const sectionGap = 16.0;
  static const iconSize = 56.0;
  static const iconGap = 16.0;
  static const titleToDescriptionGap = 4.0;
  static const minLabelToValueGap = 2.0;
  static const statusBadgeRadius = 16.0;
  static const statusBadgePadding = 8.0;

  static const _activeBadgeBackground = Color(0xFFE8F1FF);
  static const _activeBadgeForeground = Color(0xFF2F80ED);
  static const _expiredBadgeBackground = Color(0xFFFCE8E8);

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  String _statusLabel() {
    return switch (promoCode.status) {
      PromoCodeStatus.active => promoCode.expiresAt != null
          ? 'profile.promo_valid_until'.tr(
              namedArgs: {
                'date': DateFormat('dd.MM.yyyy').format(promoCode.expiresAt!),
              },
            )
          : 'profile.promo_active'.tr(),
      PromoCodeStatus.expired => 'profile.promo_expired'.tr(),
      PromoCodeStatus.used => 'profile.promo_used'.tr(),
    };
  }

  ({Color background, Color foreground}) _statusColors(bool isDark) {
    return switch (promoCode.status) {
      PromoCodeStatus.active => (
          background: isDark ? const Color(0xFF1A2940) : _activeBadgeBackground,
          foreground: isDark ? const Color(0xFF8AB4FF) : _activeBadgeForeground,
        ),
      PromoCodeStatus.expired => (
          background: isDark ? const Color(0xFF3A2020) : _expiredBadgeBackground,
          foreground: AppColors.error,
        ),
      PromoCodeStatus.used => (
          background: isDark ? AppColors.grey900 : AppColors.grey100,
          foreground: isDark ? AppColors.grey400 : AppColors.grey700,
        ),
    };
  }

  Widget _buildIcon() {
    return Image.asset(
      ResIcons.profilePromoCodes,
      width: iconSize,
      height: iconSize,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          width: iconSize,
          height: iconSize,
          child: Icon(
            Icons.local_offer_outlined,
            size: 28,
            color: AppColors.grey500,
          ),
        );
      },
    );
  }

  Widget _buildTitle(bool isDark, AppPalette palette) {
    return Text(
      promoCode.title.isNotEmpty ? promoCode.title : promoCode.code,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textHeightBehavior: _textHeightBehavior,
      style: AppTextStyles.h7.copyWith(
        height: 1.2,
        letterSpacing: 16 * -0.02,
        color: palette.title,
      ),
    );
  }

  Widget _buildDescription(bool isDark, AppPalette palette) {
    if (promoCode.description.isEmpty) {
      return const SizedBox.shrink();
    }

    return Text(
      promoCode.description,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textHeightBehavior: _textHeightBehavior,
      style: AppTextStyles.body2.copyWith(
        color: isDark ? palette.body : AppColors.grey500,
      ),
    );
  }

  Widget _buildStatusBadge(bool isDark) {
    final colors = _statusColors(isDark);

    return Container(
      padding: const EdgeInsets.all(statusBadgePadding),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(statusBadgeRadius),
      ),
      child: Text(
        _statusLabel(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textHeightBehavior: _textHeightBehavior,
        style: AppTextStyles.captionS.copyWith(
          color: colors.foreground,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TapArea(
      onTap: onTap,
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(cardRadius),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: isDark ? palette.chipBackground : AppColors.white,
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIcon(),
                const SizedBox(width: iconGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTitle(isDark, palette),
                      if (promoCode.description.isNotEmpty) ...[
                        const SizedBox(height: titleToDescriptionGap),
                        _buildDescription(isDark, palette),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: sectionGap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'profile.promo_min_order_label'.tr(),
                        textHeightBehavior: _textHeightBehavior,
                        style: AppTextStyles.caption.copyWith(
                          color: isDark ? palette.body : AppColors.grey500,
                        ),
                      ),
                      const SizedBox(height: minLabelToValueGap),
                      Text(
                        promoCode.minOrderFormatted.isNotEmpty
                            ? '${promoCode.minOrderFormatted} UZS'
                            : '${CartItemCard.formatPrice(promoCode.minOrderAmount)} UZS',
                        textHeightBehavior: _textHeightBehavior,
                        style: AppTextStyles.h7.copyWith(
                          color: palette.title,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: iconGap),
                _buildStatusBadge(isDark),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
