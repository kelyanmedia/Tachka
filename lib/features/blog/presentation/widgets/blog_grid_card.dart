import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../data/models/blog_post.dart';
import '../widgets/blog_post_image.dart';

class BlogGridCard extends StatelessWidget {
  const BlogGridCard({
    super.key,
    required this.post,
    this.onTap,
  });

  final BlogPost post;
  final VoidCallback? onTap;

  static const cardRadius = 24.0;
  static const imageHeight = 160.95;
  static const imageRadius = 24.0;
  static const contentPadding = 12.0;
  static const imageToContentGap = 12.0;
  static const titleToExcerptGap = 4.0;
  static const excerptToDateGap = 8.0;
  static const calendarIconSize = 16.0;
  static const calendarGap = 4.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TapArea(
      onTap: onTap,
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(cardRadius),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? palette.chipBackground : AppColors.white,
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlogPostImage(
              post: post,
              height: imageHeight,
              width: double.infinity,
              borderRadius: BorderRadius.circular(imageRadius),
            ),
            const SizedBox(height: imageToContentGap),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  contentPadding,
                  0,
                  contentPadding,
                  contentPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(
                            child: Text(
                              post.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textHeightBehavior: _textHeightBehavior,
                              style: AppTextStyles.h7.copyWith(
                                height: 1.2,
                                letterSpacing: 16 * -0.02,
                                color:
                                    palette.title,
                              ),
                            ),
                          ),
                          const SizedBox(height: titleToExcerptGap),
                          Flexible(
                            child: Text(
                              post.excerpt,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textHeightBehavior: _textHeightBehavior,
                              style: AppTextStyles.caption.copyWith(
                                color: isDark
                                    ? palette.subtitle
                                    : AppColors.grey500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (post.date.isNotEmpty) ...[
                      const SizedBox(height: excerptToDateGap),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            ResIcons.calendar,
                            width: calendarIconSize,
                            height: calendarIconSize,
                            colorFilter: ColorFilter.mode(
                              isDark ? palette.accent : AppColors.brand100,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: calendarGap),
                          Text(
                            post.date,
                            textHeightBehavior: _textHeightBehavior,
                            style: AppTextStyles.caption.copyWith(
                              color: isDark
                                  ? palette.subtitle
                                  : AppColors.grey500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
