import 'package:circle_flags/circle_flags.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/localization/locale_utils.dart';
import '../theme/onboarding_theme.dart';

class OnboardingLanguageButton extends StatelessWidget {
  const OnboardingLanguageButton({
    super.key,
    this.forceLightAppearance = false,
  });

  final bool forceLightAppearance;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(OnboardingTheme.languageChipRadius);
    final textColor = OnboardingTheme.languageChipText(
      context,
      forceLightAppearance: forceLightAppearance,
    );

    return Material(
      color: OnboardingTheme.languageChipFill(
        context,
        forceLightAppearance: forceLightAppearance,
      ),
      borderRadius: radius,
      child: InkWell(
        onTap: () => LocaleUtils.toggleLocale(context),
        borderRadius: radius,
        child: SizedBox(
          height: OnboardingTheme.languageChipHeight,
          child: Padding(
            padding: OnboardingTheme.languageChipPadding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(
                    OnboardingTheme.languageChipFlagRadius,
                  ),
                  child: SizedBox(
                    width: OnboardingTheme.languageChipFlagWidth,
                    height: OnboardingTheme.languageChipFlagHeight,
                    child: OverflowBox(
                      maxWidth: OnboardingTheme.languageChipFlagWidth,
                      maxHeight: OnboardingTheme.languageChipFlagWidth,
                      alignment: Alignment.center,
                      child: CircleFlag(
                        LocaleUtils.currentFlagIsoCode(context),
                        size: OnboardingTheme.languageChipFlagWidth,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: OnboardingTheme.languageChipGap),
                Text(
                  LocaleUtils.languageChipLabel(context),
                  style: AppTextStyles.body2.copyWith(
                    fontFamily: Theme.of(context).platform == TargetPlatform.iOS
                        ? '.SF Pro Text'
                        : null,
                    height: 1.4,
                    letterSpacing: 15 * -0.02,
                    color: textColor,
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
