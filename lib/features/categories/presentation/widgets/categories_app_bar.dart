import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_arrow.dart';

/// Categories / Catalog top bar — back chevron + left-aligned H4 title.
class CategoriesAppBar extends StatelessWidget {
  const CategoriesAppBar({
    super.key,
    this.title,
    this.showBackButton = true,
    this.onBack,
    this.trailing,
  });

  final String? title;
  final bool showBackButton;
  final VoidCallback? onBack;
  final Widget? trailing;

  static const borderRadius = 24.0;
  static const horizontalPadding = 16.0;
  static const bottomPadding = 16.0;
  static const titleGap = 8.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final titleColor = palette.title;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        topPadding + 8,
        horizontalPadding,
        bottomPadding,
      ),
      child: Row(
        children: [
          if (showBackButton) ...[
            AppBackButton(
              onPressed: onBack ?? () => context.pop(),
            ),
            const SizedBox(width: titleGap),
          ],
          Expanded(
            child: Text(
              title ?? 'home.categories'.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: _textHeightBehavior,
              style: AppTextStyles.h4.copyWith(color: titleColor),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: titleGap),
            trailing!,
          ],
        ],
      ),
    );
  }
}
