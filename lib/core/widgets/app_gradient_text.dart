import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_palette.dart';
import '../../app/theme/app_text_styles.dart';

/// Dark: Button S + Gradient 600 text fill. Light: Button S + brand100.
class AppGradientText extends StatelessWidget {
  const AppGradientText(
    this.text, {
    super.key,
    this.textAlign = TextAlign.center,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      textHeightBehavior: _textHeightBehavior,
      style: AppTextStyles.buttonS.copyWith(
        // Opaque fill required for [ShaderMask] gradient; light uses brand.
        color: isDark ? Colors.white : AppColors.brand100,
      ),
    );

    if (!isDark) return label;

    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => AppPalette.gradient600.createShader(bounds),
      child: label,
    );
  }
}
