import 'package:circle_flags/circle_flags.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/localization/locale_utils.dart';
import '../theme/auth_theme.dart';

class AuthLanguageButton extends StatelessWidget {
  const AuthLanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AuthTheme.languageChipRadius);
    final flagCode = LocaleUtils.currentFlagIsoCode(context);

    return Material(
      color: AuthTheme.languageChipFillColor(context),
      borderRadius: radius,
      child: InkWell(
        onTap: () => LocaleUtils.toggleLocale(context),
        borderRadius: radius,
        child: SizedBox(
          height: AuthTheme.languageChipHeight,
          child: Padding(
            padding: AuthTheme.languageChipPadding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    AuthTheme.languageChipFlagRadius,
                  ),
                  child: SizedBox(
                    width: AuthTheme.languageChipFlagWidth,
                    height: AuthTheme.languageChipFlagHeight,
                    child: OverflowBox(
                      maxWidth: AuthTheme.languageChipFlagWidth,
                      maxHeight: AuthTheme.languageChipFlagWidth,
                      alignment: Alignment.center,
                      child: CircleFlag(
                        flagCode,
                        size: AuthTheme.languageChipFlagWidth,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AuthTheme.languageChipGap),
                Text(
                  LocaleUtils.languageChipLabel(context),
                  style: AppTextStyles.body2.copyWith(
                    fontFamily: Theme.of(context).platform == TargetPlatform.iOS
                        ? '.SF Pro Text'
                        : null,
                    height: 1.4,
                    letterSpacing: 15 * -0.02,
                    color: AuthTheme.languageChipTextColor(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
