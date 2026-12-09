import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/share/social_share.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../data/models/blog_post.dart';
import '../../providers/blog_provider.dart';
import '../widgets/blog_other_news_card.dart';
import '../widgets/blog_post_image.dart';

class BlogDetailScreen extends ConsumerWidget {
  const BlogDetailScreen({
    super.key,
    required this.blogId,
  });

  final String blogId;

  static const horizontalPadding = 16.0;
  static const imageRadius = 16.0;
  /// Figma social circle — 39×39, Base/White + Grey 600 1px stroke.
  static const socialButtonSize = 39.0;
  static const socialIconSize = 18.0;
  static const socialButtonBorder = AppColors.grey600;
  static const calendarIconSize = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final postAsync = ref.watch(blogPostByIdProvider(blogId));
    final otherPostsAsync = ref.watch(otherBlogPostsProvider(blogId));

    return postAsync.when(
      loading: () => Scaffold(
        backgroundColor: context.scaffoldFill,
        body: const PageLoadingShimmer.article(),
      ),
      error: (_, _) => Scaffold(
        backgroundColor: context.scaffoldFill,
        body: Center(
          child: Text(
            'blog.not_found'.tr(),
            textHeightBehavior: _textHeightBehavior,
          ),
        ),
      ),
      data: (post) {
        if (post == null) {
          return Scaffold(
            backgroundColor: context.scaffoldFill,
            body: Center(
              child: Text(
                'blog.not_found'.tr(),
                textHeightBehavior: _textHeightBehavior,
              ),
            ),
          );
        }

        return _BlogDetailContent(
          post: post,
          otherPostsAsync: otherPostsAsync,
          topPadding: topPadding,
        );
      },
    );
  }
}

class _BlogDetailContent extends StatelessWidget {
  const _BlogDetailContent({
    required this.post,
    required this.otherPostsAsync,
    required this.topPadding,
  });

  final BlogPost post;
  final AsyncValue<List<BlogPost>> otherPostsAsync;
  final double topPadding;

  static const horizontalPadding = BlogDetailScreen.horizontalPadding;
  static const imageRadius = BlogDetailScreen.imageRadius;
  static const calendarIconSize = BlogDetailScreen.calendarIconSize;

  static const _textHeightBehavior = BlogDetailScreen._textHeightBehavior;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              topPadding + 8,
              horizontalPadding,
              16,
            ),
            child: Row(
              children: [
                AppBackButton(
                  onPressed: () => context.pop(),
                ),
                Expanded(
                  child: Text(
                    'blog.news_detail_title'.tr(),
                    textHeightBehavior: _textHeightBehavior,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0,
                      height: 1,
                      color: palette.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: BlogPostImage(
                      post: post,
                      width: double.infinity,
                      height: 200,
                      borderRadius: BorderRadius.circular(imageRadius),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.title,
                          textHeightBehavior: _textHeightBehavior,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                            height: 1.2,
                            color: palette.title,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          post.body,
                          textHeightBehavior: _textHeightBehavior,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0,
                            height: 1.5,
                            color: palette.subtitle,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'blog.share'.tr(),
                          textHeightBehavior: _textHeightBehavior,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0,
                            height: 1,
                            color: palette.title,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _SocialButton(
                              iconPath: ResIcons.instagram,
                              onTap: () => _share(
                                context,
                                SocialShareNetwork.instagram,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _SocialButton(
                              iconPath: ResIcons.telegram,
                              onTap: () => _share(
                                context,
                                SocialShareNetwork.telegram,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _SocialButton(
                              iconPath: ResIcons.facebook,
                              onTap: () => _share(
                                context,
                                SocialShareNetwork.facebook,
                              ),
                            ),
                            const Spacer(),
                            SvgPicture.asset(
                              ResIcons.calendar,
                              width: calendarIconSize,
                              height: calendarIconSize,
                              colorFilter: ColorFilter.mode(
                                palette.accent,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              post.date,
                              textHeightBehavior: _textHeightBehavior,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                letterSpacing: 0,
                                height: 1,
                                color: palette.subtitle,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: Text(
                      'blog.other_news'.tr(),
                      textHeightBehavior: _textHeightBehavior,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.2,
                        color: palette.title,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  otherPostsAsync.when(
                    loading: () => const PageLoadingShimmer.horizontalCards(
                      itemHeight: 320,
                    ),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (otherPosts) {
                      if (otherPosts.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return SizedBox(
                        height: BlogOtherNewsCard.heightOf(context),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: horizontalPadding,
                          ),
                          itemCount: otherPosts.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final otherPost = otherPosts[index];
                            return BlogOtherNewsCard(
                              post: otherPost,
                              onTap: () => context.pushReplacement(
                                RouteNames.blogDetailPath(otherPost.id),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _share(
    BuildContext context,
    SocialShareNetwork network,
  ) {
    return SocialShare.share(
      context: context,
      network: network,
      title: post.title,
      url: AppConfig.blogWebUrl(post.id),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.iconPath,
    required this.onTap,
  });

  final String iconPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = BlogDetailScreen.socialButtonSize;

    return TapArea(
      onTap: onTap,
      borderRadius: BorderRadius.circular(size / 2),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(
            color: BlogDetailScreen.socialButtonBorder,
            width: 1,
          ),
        ),
        child: SvgPicture.asset(
          iconPath,
          width: BlogDetailScreen.socialIconSize,
          height: BlogDetailScreen.socialIconSize,
          fit: BoxFit.contain,
          colorFilter: const ColorFilter.mode(
            AppColors.grey600,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
