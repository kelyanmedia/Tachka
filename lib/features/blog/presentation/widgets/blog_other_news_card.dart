import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../home/presentation/widgets/home_pill_button.dart';
import '../../data/models/blog_post.dart';
import '../widgets/blog_post_image.dart';
import '../../../../app/theme/app_palette.dart';

class BlogOtherNewsCard extends StatelessWidget {
  const BlogOtherNewsCard({super.key, required this.post, this.onTap});

  final BlogPost post;
  final VoidCallback? onTap;

  static const width = 280.0;
  static const cardRadius = 24.0;
  static const imageHeight = 140.0;
  static const buttonWidth = 108.0;
  static const buttonHeight = 28.0;
  static const buttonRadius = 100.0;
  static const calendarIconSize = 12.0;
  static const _contentPadding = 12.0;

  /// Card height that fits image, 2-line title, 2-line excerpt and the
  /// date row without empty space at the bottom.
  static double heightOf(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final titleHeight = scaler.scale(15) * 1.2 * 2;
    final excerptHeight = scaler.scale(13) * 1.3 * 2;
    return imageHeight +
        _contentPadding * 2 +
        titleHeight +
        6 +
        excerptHeight +
        12 +
        buttonHeight +
        2;
  }

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return SizedBox(
      width: width,
      child: TapArea(
        onTap: onTap,
        color: palette.surface,
        borderRadius: BorderRadius.circular(cardRadius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(cardRadius),
              ),
              child: BlogPostImage(
                post: post,
                height: imageHeight,
                width: width,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(_contentPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.2,
                        color: palette.title,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      post.excerpt,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0,
                        height: 1.3,
                        color: palette.subtitle,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Spacer(),
                    Row(
                      children: [
                        SvgPicture.asset(
                          ResIcons.calendar,
                          width: calendarIconSize,
                          height: calendarIconSize,
                          colorFilter: ColorFilter.mode(
                            palette.accent,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          post.date,
                          textHeightBehavior: _textHeightBehavior,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0,
                            height: 1,
                            color: palette.title,
                          ),
                        ),
                        const Spacer(),
                        HomePillButton(
                          label: 'home.view'.tr(),
                          width: buttonWidth,
                          height: buttonHeight,
                          borderRadius: buttonRadius,
                          fontSize: 12,
                          arrowSize: 12,
                          arrowSpacing: 4,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ],
                    ),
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
