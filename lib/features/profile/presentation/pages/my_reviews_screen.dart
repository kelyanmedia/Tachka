import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../home/presentation/models/home_models.dart';
import '../../../home/presentation/widgets/product_detail_sheet.dart';
import '../models/user_review.dart';
import '../providers/user_reviews_provider.dart';
import '../widgets/my_review_card.dart';

class MyReviewsScreen extends ConsumerWidget {
  const MyReviewsScreen({super.key});

  static const horizontalPadding = 16.0;
  static const listTopGap = 8.0;
  static const cardSpacing = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  void _openProduct(UserReview review) {
    final slug = review.productSlug.trim();
    if (slug.isEmpty) return;

    ProductDetailSheet.show(
      HomeProductItem(
        id: slug,
        productId: int.tryParse(review.productId),
        title: review.title,
        subtitle: '',
        price: 0,
        oldPrice: 0,
        imagePaths:
            review.imagePath.isNotEmpty ? [review.imagePath] : const [],
        usePlaceholderContent: false,
      ),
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
    final reviewsAsync = ref.watch(userReviewsProvider);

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
                    'profile.my_reviews'.tr(),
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
            child: reviewsAsync.when(
              loading: () => const PageLoadingShimmer.list(
                itemHeight: 140,
                separator: 16,
              ),
              error: (error, stackTrace) => Center(
                child: IconButton(
                  onPressed: () => ref.invalidate(userReviewsProvider),
                  icon: Icon(
                    Icons.refresh_rounded,
                    color: palette.title,
                  ),
                ),
              ),
              data: (reviews) {
                if (reviews.isEmpty) {
                  return Center(
                    child: Text(
                      'profile.my_reviews_empty'.tr(),
                      textHeightBehavior: _textHeightBehavior,
                      style: AppTextStyles.body1.copyWith(
                        color: isDark ? palette.body : AppColors.grey500,
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(userReviewsProvider);
                    await ref.read(userReviewsProvider.future);
                  },
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      listTopGap,
                      horizontalPadding,
                      bottomPadding + 24,
                    ),
                    itemCount: reviews.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: cardSpacing),
                    itemBuilder: (context, index) {
                      final review = reviews[index];

                      return MyReviewCard(
                        review: review,
                        onOpenReview: () => _openProduct(review),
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
