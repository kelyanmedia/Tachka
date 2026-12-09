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
import '../providers/promo_codes_provider.dart';
import '../widgets/promo_code_card.dart';

class MyPromoCodesScreen extends ConsumerWidget {
  const MyPromoCodesScreen({super.key});

  static const horizontalPadding = 16.0;
  static const listTopGap = 8.0;
  static const cardSpacing = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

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
    final promoCodesAsync = ref.watch(promoCodesProvider);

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
                    'profile.promo_codes'.tr(),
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
            child: promoCodesAsync.when(
              loading: () => const PageLoadingShimmer.list(
                itemHeight: 148,
                separator: 16,
              ),
              error: (error, stackTrace) => Center(
                child: IconButton(
                  onPressed: () => ref.invalidate(promoCodesProvider),
                  icon: Icon(
                    Icons.refresh_rounded,
                    color: palette.title,
                  ),
                ),
              ),
              data: (promoCodes) {
                if (promoCodes.isEmpty) {
                  return Center(
                    child: Text(
                      'profile.promo_codes_empty'.tr(),
                      textHeightBehavior: _textHeightBehavior,
                      style: AppTextStyles.body1.copyWith(
                        color: isDark ? palette.body : AppColors.grey500,
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(promoCodesProvider);
                    await ref.read(promoCodesProvider.future);
                  },
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      listTopGap,
                      horizontalPadding,
                      bottomPadding + 24,
                    ),
                    itemCount: promoCodes.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: cardSpacing),
                    itemBuilder: (context, index) {
                      return PromoCodeCard(
                        promoCode: promoCodes[index],
                        onTap: () => context.push(
                          RouteNames.promoCodeDetailPath(promoCodes[index].id),
                        ),
                      );
                    },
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
