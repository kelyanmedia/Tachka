import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../cart/presentation/widgets/cart_item_card.dart';
import '../providers/promo_codes_provider.dart';

class PromoCodeDetailScreen extends ConsumerWidget {
  const PromoCodeDetailScreen({
    super.key,
    required this.promoCodeId,
  });

  final String promoCodeId;

  static const horizontalPadding = 16.0;
  static const cardRadius = 24.0;
  static const cardPadding = 16.0;
  static const sectionGap = 16.0;
  static const titleToDescriptionGap = 4.0;
  static const fieldRadius = 12.0;
  static const fieldHeight = 56.0;
  static const copyButtonSize = 56.0;
  static const copyButtonRadius = 16.0;
  static const codeToCopyGap = 16.0;
  static const infoLabelToValueGap = 2.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  void _copyCode(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('profile.promo_code_copied'.tr())),
    );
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
    final promoCodeAsync = ref.watch(promoCodeByIdProvider(promoCodeId));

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
                    'profile.promo_code_title'.tr(),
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
          ),
          Expanded(
            child: promoCodeAsync.when(
              loading: () => const PageLoadingShimmer.article(),
              error: (error, stackTrace) => Center(
                child: IconButton(
                  onPressed: () =>
                      ref.invalidate(promoCodeByIdProvider(promoCodeId)),
                  icon: Icon(
                    Icons.refresh_rounded,
                    color: palette.title,
                  ),
                ),
              ),
              data: (promoCode) {
                if (promoCode == null) {
                  return Center(
                    child: Text(
                      'profile.promo_code_not_found'.tr(),
                      textHeightBehavior: _textHeightBehavior,
                      style: AppTextStyles.body1.copyWith(
                        color: isDark ? palette.body : AppColors.grey500,
                      ),
                    ),
                  );
                }

                final minOrderValue = promoCode.minOrderFormatted.isNotEmpty
                    ? '${promoCode.minOrderFormatted} UZS'
                    : '${CartItemCard.formatPrice(promoCode.minOrderAmount)} UZS';
                final maxUsesValue = promoCode.maxUses?.toString() ?? '—';

                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    bottomPadding + 24,
                  ),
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
                        Text(
                          promoCode.title,
                          textHeightBehavior: _textHeightBehavior,
                          style: AppTextStyles.h7.copyWith(
                            height: 1.2,
                            letterSpacing: 16 * -0.02,
                            color: palette.title,
                          ),
                        ),
                        if (promoCode.description.isNotEmpty) ...[
                          const SizedBox(height: titleToDescriptionGap),
                          Text(
                            promoCode.description,
                            textHeightBehavior: _textHeightBehavior,
                            style: AppTextStyles.body2.copyWith(
                              color: isDark
                                  ? palette.subtitle
                                  : AppColors.grey500,
                            ),
                          ),
                        ],
                        const SizedBox(height: sectionGap),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: fieldHeight,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? palette.surface
                                      : AppColors.grey100,
                                  borderRadius:
                                      BorderRadius.circular(fieldRadius),
                                ),
                                child: Text(
                                  promoCode.code,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textHeightBehavior: _textHeightBehavior,
                                  style: AppTextStyles.body1.copyWith(
                                    color: isDark
                                        ? palette.title
                                        : AppColors.black,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: codeToCopyGap),
                            TapArea(
                              onTap: () => _copyCode(context, promoCode.code),
                              borderRadius:
                                  BorderRadius.circular(copyButtonRadius),
                              color: AppColors.brand100,
                              child: SizedBox(
                                width: copyButtonSize,
                                height: copyButtonSize,
                                child: Icon(
                                  Icons.copy_rounded,
                                  size: 22,
                                  color: isDark ? palette.title : AppColors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: sectionGap),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _InfoColumn(
                                isDark: isDark,
                                palette: palette,
                                label: 'profile.promo_min_order_label'.tr(),
                                value: minOrderValue,
                              ),
                            ),
                            Expanded(
                              child: _InfoColumn(
                                isDark: isDark,
                                palette: palette,
                                label: 'profile.promo_max_uses_label'.tr(),
                                value: maxUsesValue,
                              ),
                            ),
                          ],
                        ),
                        if (promoCode.usedOrderNumber != null &&
                            promoCode.usedOrderNumber!.isNotEmpty) ...[
                          const SizedBox(height: sectionGap),
                          _InfoColumn(
                            isDark: isDark,
                            palette: palette,
                            label: 'profile.promo_used_order_label'.tr(),
                            value: promoCode.usedOrderNumber!,
                          ),
                        ],
                        if (promoCode.expiresAt != null) ...[
                          const SizedBox(height: sectionGap),
                          _InfoColumn(
                            isDark: isDark,
                            palette: palette,
                            label: 'profile.promo_expires_label'.tr(),
                            value: DateFormat('dd.MM.yyyy')
                                .format(promoCode.expiresAt!),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  const _InfoColumn({
    required this.isDark,
    required this.palette,
    required this.label,
    required this.value,
  });

  final bool isDark;
  final AppPalette palette;
  final String label;
  final String value;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textHeightBehavior: _textHeightBehavior,
          style: AppTextStyles.caption.copyWith(
            color: isDark ? palette.body : AppColors.grey500,
          ),
        ),
        const SizedBox(height: PromoCodeDetailScreen.infoLabelToValueGap),
        Text(
          value,
          textHeightBehavior: _textHeightBehavior,
          style: AppTextStyles.h7.copyWith(
            color: palette.title,
          ),
        ),
      ],
    );
  }
}
