import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../blog/data/models/blog_post.dart';
import '../../../blog/presentation/widgets/blog_post_image.dart';
import '../theme/home_layout.dart';
import 'home_edge_to_edge_list.dart';
import 'home_pill_button.dart';
import 'home_section_header.dart';

class HomeBlogCard extends StatelessWidget {
  const HomeBlogCard({
    super.key,
    required this.post,
    this.onTap,
  });

  final BlogPost post;
  final VoidCallback? onTap;

  static const width = 312.0;
  static const borderRadius = 24.0;
  static const contentGap = 16.0;
  static const textHorizontalPadding = 14.0;
  static const bottomPadding = 16.0;
  static const imageHeight = 160.95;
  static const imageBorderRadius = borderRadius;
  static const buttonWidth = 144.0;
  static const buttonHeight = 40.0;
  static const buttonRadius = 16.0;
  static const buttonPadding = EdgeInsets.fromLTRB(12, 4, 12, 4);
  static const buttonContentGap = 8.0;
  static const buttonArrowSize = 20.0;
  static const calendarIconSize = 20.0;

  static const totalHeight = imageHeight +
      contentGap +
      36.0 + // title (2 × 18px)
      contentGap +
      42.0 + // excerpt (2 × 15px @ 140%)
      contentGap +
      buttonHeight +
      bottomPadding;

  static const _titleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1,
    letterSpacing: 0,
  );

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? palette.surface : AppColors.white;

    return TapArea(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            BlogPostImage(
              post: post,
              height: imageHeight,
              width: width,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.circular(imageBorderRadius),
            ),
            const SizedBox(height: contentGap),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: textHorizontalPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: _titleStyle.copyWith(
                      color: palette.title,
                    ),
                  ),
                  const SizedBox(height: contentGap),
                  Text(
                    post.excerpt,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: AppTextStyles.body2.copyWith(
                      color: isDark ? palette.body : AppColors.grey500,
                    ),
                  ),
                  const SizedBox(height: contentGap),
                  Padding(
                    padding: const EdgeInsets.only(bottom: bottomPadding),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              ResIcons.calendar,
                              width: calendarIconSize,
                              height: calendarIconSize,
                              colorFilter: ColorFilter.mode(
                                isDark ? palette.accent : AppColors.grey600,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              post.date,
                              textHeightBehavior: _textHeightBehavior,
                              style: AppTextStyles.body2.copyWith(
                                color: isDark
                                    ? palette.title
                                    : AppColors.grey600,
                              ),
                            ),
                          ],
                        ),
                        HomePillButton(
                          label: 'home.view'.tr(),
                          width: buttonWidth,
                          height: buttonHeight,
                          borderRadius: 100,
                          padding: buttonPadding,
                          arrowSize: buttonArrowSize,
                          arrowSpacing: buttonContentGap,
                          useButtonSLabel: true,
                          useSecondaryGradientStyle: !isDark,
                          foregroundColor:
                              isDark ? null : AppColors.black,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeBlogSection extends StatelessWidget {
  const HomeBlogSection({
    super.key,
    required this.posts,
  });

  final List<BlogPost> posts;

  static const cardSpacing = 12.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HomeSectionHeader(
          titleKey: 'home.blog',
          onTap: () => context.push(RouteNames.blog),
        ),
        const SizedBox(height: HomeLayout.headerToContentSpacing),
        HomeEdgeToEdgeList(
          height: HomeBlogCard.totalHeight,
          itemCount: posts.length,
          separatorBuilder: (context, index) =>
              const SizedBox(width: cardSpacing),
          itemBuilder: (context, index) {
            final post = posts[index];
            return HomeBlogCard(
              post: post,
              onTap: () => context.push(RouteNames.blogDetailPath(post.id)),
            );
          },
        ),
      ],
    );
  }
}
