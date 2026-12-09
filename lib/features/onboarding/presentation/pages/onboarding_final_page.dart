import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../widgets/onboarding_language_button.dart';
import '../widgets/onboarding_logo.dart';
import '../widgets/onboarding_welcome_buttons.dart';

class OnboardingFinalPage extends StatelessWidget {
  const OnboardingFinalPage({
    super.key,
    required this.onRegister,
    required this.onGuest,
  });

  final VoidCallback onRegister;
  final VoidCallback onGuest;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final isIos = Theme.of(context).platform == TargetPlatform.iOS;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2E2218),
            Color(0xFF14100C),
            Color(0xFF000000),
          ],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  const OnboardingLogo(height: 300),
                  const SizedBox(height: 20),
                  Text(
                    'onboarding.welcome.title'.tr(),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h2.copyWith(
                      fontFamily: isIos ? '.SF Pro Display' : null,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'onboarding.welcome.description'.tr(),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body1.copyWith(
                      fontFamily: isIos ? '.SF Pro Text' : null,
                      color: AppColors.grey300,
                    ),
                  ),
                  const Spacer(),
                  OnboardingWelcomeButtons(
                    onRegister: onRegister,
                    onGuest: onGuest,
                  ),
                  SizedBox(height: bottomPadding),
                ],
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            right: 16,
            child: const OnboardingLanguageButton(
              forceLightAppearance: true,
            ),
          ),
        ],
      ),
    );
  }
}
