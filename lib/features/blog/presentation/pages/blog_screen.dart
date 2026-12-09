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
import '../../providers/blog_provider.dart';
import '../widgets/blog_category_chip.dart';
import '../widgets/blog_grid_card.dart';

class BlogScreen extends ConsumerWidget {
  const BlogScreen({super.key});

  static const horizontalPadding = 16.0;
  static const headerToChipsGap = 16.0;
  static const chipsToGridGap = 16.0;
  static const gridSpacing = 16.0;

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
    final categoriesAsync = ref.watch(blogCategoriesProvider);
    final selectedSlug = ref.watch(effectiveBlogCategorySlugProvider);
    final postsAsync = ref.watch(filteredBlogPostsProvider);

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
                        'blog.title'.tr(),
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
                const SizedBox(height: headerToChipsGap),
                categoriesAsync.when(
                  loading: () => const PageLoadingShimmer.chips(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (categories) {
                    if (categories.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Padding(
                      // Header inset is 4 so the back icon sits correctly.
                      // Chips must line up with the 16px grid.
                      padding: const EdgeInsets.only(
                        left: horizontalPadding - 4,
                      ),
                      child: SizedBox(
                      height: BlogCategoryChip.height,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (var index = 0;
                                index < categories.length;
                                index++) ...[
                              if (index > 0)
                                const SizedBox(width: BlogCategoryChip.chipGap),
                              BlogCategoryChip(
                                label: categories[index].label,
                                isSelected:
                                    selectedSlug == categories[index].slug,
                                onTap: () {
                                  ref
                                      .read(
                                        blogSelectedCategorySlugProvider
                                            .notifier,
                                      )
                                      .state = categories[index].slug;
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: postsAsync.when(
              loading: () => const PageLoadingShimmer.blogGrid(),
              error: (_, _) => Center(
                child: Text(
                  'auth.request_failed'.tr(),
                  textHeightBehavior: _textHeightBehavior,
                  style: AppTextStyles.body1.copyWith(
                    color: isDark ? palette.body : AppColors.grey500,
                  ),
                ),
              ),
              data: (posts) => posts.isEmpty
                  ? Center(
                      child: Text(
                        'blog.empty'.tr(),
                        textHeightBehavior: _textHeightBehavior,
                        style: AppTextStyles.body1.copyWith(
                          color: isDark ? palette.body : AppColors.grey500,
                        ),
                      ),
                    )
                  : GridView.builder(
                      addAutomaticKeepAlives: false,
                      cacheExtent: 280,
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        0,
                        horizontalPadding,
                        bottomPadding + 24,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: gridSpacing,
                        mainAxisSpacing: gridSpacing,
                        childAspectRatio: 0.60,
                      ),
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return BlogGridCard(
                          post: post,
                          onTap: () => context.push(
                            RouteNames.blogDetailPath(post.id),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
