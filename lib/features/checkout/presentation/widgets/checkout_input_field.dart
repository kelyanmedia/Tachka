import 'package:flutter/material.dart';

import '../../../auth/presentation/theme/auth_input_styles.dart';
import '../../../auth/presentation/theme/auth_theme.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class CheckoutInputField extends StatelessWidget {
  const CheckoutInputField({
    super.key,
    this.label,
    this.controller,
    this.hintText,
    this.keyboardType,
    this.maxLines = 1,
    this.suffix,
    this.autofillHints,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
    this.fillColor,
  });

  final String? label;
  final TextEditingController? controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final int maxLines;
  final Widget? suffix;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final Color? fillColor;

  static const fieldHeight = 56.0;
  static const borderRadius = 12.0;
  static const horizontalPadding = 16.0;
  static const innerGap = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static Color labelColor(BuildContext context) {
    return AppTextStyles.fieldLabelOn(context).color!;
  }

  static TextStyle labelStyle(BuildContext context) {
    return AppTextStyles.fieldLabelOn(context).copyWith(
      fontFamily: Theme.of(context).platform == TargetPlatform.iOS
          ? '.SF Pro Text'
          : null,
    );
  }

  static BoxDecoration fieldDecoration(
    BuildContext context, {
    Color? fillColor,
  }) {
    final isDark = AuthTheme.isDark(context);

    return BoxDecoration(
      // Dark: Grey 800 fill, no stroke (Figma). Light: white.
      color: fillColor ??
          (isDark ? AuthTheme.fieldFillColor(context) : AppColors.white),
      borderRadius: BorderRadius.circular(borderRadius),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMultiline = maxLines > 1;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            textHeightBehavior: _textHeightBehavior,
            style: labelStyle(context),
          ),
          const SizedBox(height: 8),
        ],
        Container(
          width: double.infinity,
          height: isMultiline ? null : fieldHeight,
          constraints:
              isMultiline ? const BoxConstraints(minHeight: 120) : null,
          decoration: fieldDecoration(context, fillColor: fillColor),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            isMultiline ? horizontalPadding : 0,
            horizontalPadding,
            isMultiline ? horizontalPadding : 0,
          ),
          alignment: isMultiline ? null : Alignment.center,
          child: suffix == null
              ? TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  maxLines: maxLines,
                  autofillHints: autofillHints,
                  onChanged: onChanged,
                  textInputAction: textInputAction,
                  autocorrect: keyboardType != TextInputType.emailAddress,
                  style: AuthInputStyles.valueStyleFor(context),
                  scrollPadding: EdgeInsets.only(bottom: keyboardInset + 48),
                  decoration: AuthInputStyles.inputDecoration(
                    context,
                    hintText: hintText,
                  ),
                )
              : Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        keyboardType: keyboardType,
                        autofillHints: autofillHints,
                        onChanged: onChanged,
                        textInputAction: textInputAction,
                        autocorrect:
                            keyboardType != TextInputType.emailAddress,
                        style: AuthInputStyles.valueStyleFor(context),
                        scrollPadding:
                            EdgeInsets.only(bottom: keyboardInset + 48),
                        decoration: AuthInputStyles.inputDecoration(
                          context,
                          hintText: hintText,
                        ),
                      ),
                    ),
                    const SizedBox(width: innerGap),
                    suffix!,
                  ],
                ),
        ),
      ],
    );
  }
}
