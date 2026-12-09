import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../partners/presentation/providers/partners_provider.dart';
import '../../../partners/presentation/widgets/partners_section.dart';

class AboutAppScreen extends ConsumerWidget {
  const AboutAppScreen({super.key});

  static const horizontalPadding = 16.0;
  static const logoSize = 120.0;
  static const logoRadius = 20.0;
  static const logoToHeadlineGap = 24.0;
  static const blockGap = 16.0;

  /// Figma Heading/H3 — 26px semibold, line height 30px, black.
  static TextStyle headlineStyle(Color color) {
    return TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w600,
      height: 30 / 26,
      letterSpacing: 0,
      color: color,
    );
  }

  /// Figma Body/Body 1 — 16px regular, line height 140%, grey800.
  static TextStyle bodyStyle(Color color) {
    return AppTextStyles.body1.copyWith(color: color);
  }

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  Color _pageBackground(BuildContext context) {
    return context.scaffoldFill;
  }

  Color _headlineColor(AppPalette palette, bool isDark) {
    return palette.title;
  }

  Color _bodyColor(AppPalette palette, bool isDark) {
    // Figma dark About — body copy matches title (white).
    return isDark ? palette.title : AppColors.grey800;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBackground = _pageBackground(context);
    final headlineColor = _headlineColor(palette, isDark);
    final bodyColor = _bodyColor(palette, isDark);
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final partnersAsync = ref.watch(partnersProvider);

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
                    'profile.about_app'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: _textHeightBehavior,
                    style: AppTextStyles.h4.copyWith(
                      color: headlineColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                0,
                horizontalPadding,
                bottomPadding + 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(logoRadius),
                    child: Image.asset(
                      ResImages.appIcon,
                      width: logoSize,
                      height: logoSize,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: logoToHeadlineGap),
                  Text(
                    'about_app.headline'.tr(),
                    textAlign: TextAlign.center,
                    textHeightBehavior: _textHeightBehavior,
                    style: headlineStyle(headlineColor),
                  ),
                  const SizedBox(height: blockGap),
                  Text(
                    'about_app.intro'.tr(),
                    textAlign: TextAlign.center,
                    textHeightBehavior: _textHeightBehavior,
                    style: bodyStyle(bodyColor),
                  ),
                  const SizedBox(height: blockGap),
                  Text(
                    'about_app.body1'.tr(),
                    textAlign: TextAlign.center,
                    textHeightBehavior: _textHeightBehavior,
                    style: bodyStyle(bodyColor),
                  ),
                  const SizedBox(height: blockGap),
                  Text(
                    'about_app.body2'.tr(),
                    textAlign: TextAlign.center,
                    textHeightBehavior: _textHeightBehavior,
                    style: bodyStyle(bodyColor),
                  ),
                  partnersAsync.when(
                    data: (partners) => partners.isEmpty
                        ? const SizedBox.shrink()
                        : SizedBox(
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 32),
                              child: PartnersSection(partners: partners),
                            ),
                          ),
                    loading: () => const Padding(
                      padding: EdgeInsets.only(top: 32),
                      child: PageLoadingShimmer.horizontalCards(
                        itemCount: 4,
                        itemHeight: 96,
                        radius: 16,
                      ),
                    ),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
