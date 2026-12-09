import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/figma_effect100_surface.dart';
import '../../../home/presentation/models/home_models.dart';
import '../extensions/category_display.dart';
import 'category_card_icon.dart';

class CategoryGridCard extends StatelessWidget {
  const CategoryGridCard({super.key, required this.category, this.onTap});

  final HomeCategoryItem category;
  final VoidCallback? onTap;

  /// Figma catalog category card — Fill 188, Hug 126, min width 179.
  static const designWidth = 188.0;
  static const designHeight = 126.0;
  static const minWidth = 179.0;
  static const borderRadius = 24.0;
  static const padding = 16.0;
  static const contentGap = 16.0;

  /// Phone cells in the 3-column catalog are ~110px wide. The home carousel
  /// stays on the Figma size; only narrower cards use this denser layout.
  static const compactMaxWidth = 160.0;
  static const compactRadius = 18.0;
  static const compactPadding = 10.0;
  static const compactGap = 6.0;
  static const compactAspectRatio = 0.92;

  static bool isCompact(double width) => width < compactMaxWidth;

  static double catalogAspectRatio(double cellWidth) {
    if (isCompact(cellWidth)) return compactAspectRatio;
    return designWidth / designHeight;
  }

  static TextStyle titleStyle({required Color color, required bool compact}) {
    if (!compact) return AppTextStyles.buttonS.copyWith(color: color);
    return AppTextStyles.caption.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      height: 1.15,
      letterSpacing: -0.2,
      color: color,
    );
  }

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = palette.title;
    final fill = isDark ? FigmaEffect100.darkFill : FigmaEffect100.lightFill;

    return GestureDetector(
      onTap: onTap ?? () => context.push(RouteNames.categoryDetailPath(category.id)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = isCompact(constraints.maxWidth);
          final inset = compact ? compactPadding : padding;
          final gap = compact ? compactGap : contentGap;
          final radius = BorderRadius.circular(
            compact ? compactRadius : borderRadius,
          );
          return FigmaEffect100Surface(
            applyBackgroundBlur: false,
            borderRadius: radius,
            fill: fill,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              constraints: BoxConstraints(
                minWidth: constraints.maxWidth >= minWidth ? minWidth : 0,
              ),
              padding: EdgeInsets.fromLTRB(inset, inset, inset, inset - 2),
              child: Column(
                children: [
                  Text(
                    category.displayLabel(context),
                    maxLines: compact ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    textHeightBehavior: _textHeightBehavior,
                    style: titleStyle(color: titleColor, compact: compact),
                  ),
                  SizedBox(height: gap),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: CategoryCardIcon(category: category),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
