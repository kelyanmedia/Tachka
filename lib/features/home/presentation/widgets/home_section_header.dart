import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/section_arrow_icon.dart';
import '../theme/home_layout.dart';

class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.titleKey,
    this.onTap,
  });

  final String titleKey;
  final VoidCallback? onTap;

  static const trailingIconSize = SectionArrowIcon.defaultSize;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  double _contentWidth(BuildContext context) {
    final availableWidth =
        MediaQuery.sizeOf(context).width - HomeLayout.screenHorizontalPadding * 2;
    return availableWidth.clamp(0, HomeLayout.contentWidth).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final titleColor = palette.title;

    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: _contentWidth(context),
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 0,
              vertical: HomeLayout.headerInnerVerticalPadding,
            ),
            decoration: BoxDecoration(
              color: palette.sectionHeaderFill,
              borderRadius:
                  BorderRadius.circular(HomeLayout.headerBorderRadius),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  titleKey.tr(),
                  textHeightBehavior: _textHeightBehavior,
                  style: AppTextStyles.h4.copyWith(color: titleColor),
                ),
                SectionArrowIcon(
                  size: trailingIconSize,
                  color: titleColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
