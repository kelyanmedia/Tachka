import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../app/theme/app_palette.dart';
import '../../app/theme/app_primary_button.dart';
import '../../app/theme/app_text_styles.dart';
import 'common_effect_button.dart';

class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    super.key,
    required this.message,
  });

  final String message;

  static const _dialogRadius = 20.0;
  static const _horizontalMargin = 48.0;
  static const _buttonGap = 8.0;
  static const _buttonRadius = 100.0;
  static const _buttonHeight = 44.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static Future<bool?> show(
    BuildContext context, {
    required String message,
  }) {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (context) => AppConfirmDialog(message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Dialog(
      backgroundColor: palette.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: _horizontalMargin),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_dialogRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              textHeightBehavior: _textHeightBehavior,
              style: AppTextStyles.body1.copyWith(
                color: palette.title,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppPrimaryButton(
                    label: 'cart.remove_yes'.tr(),
                    onPressed: () => Navigator.of(context).pop(true),
                    height: _buttonHeight,
                    radius: _buttonRadius,
                    padding: EdgeInsets.zero,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: _buttonGap),
                Expanded(
                  child: CommonEffectButton(
                    label: 'cart.remove_no'.tr(),
                    onPressed: () => Navigator.of(context).pop(false),
                    height: _buttonHeight,
                    radius: _buttonRadius,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
