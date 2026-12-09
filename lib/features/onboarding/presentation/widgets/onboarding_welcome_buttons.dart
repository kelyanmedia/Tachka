import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'onboarding_button.dart';

class OnboardingWelcomeButtons extends StatelessWidget {
  const OnboardingWelcomeButtons({
    super.key,
    required this.onRegister,
    required this.onGuest,
  });

  final VoidCallback onRegister;
  final VoidCallback onGuest;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        OnboardingButton(
          label: 'onboarding.register'.tr(),
          onPressed: onRegister,
          variant: OnboardingButtonVariant.welcomeRegister,
        ),
        const SizedBox(height: 16),
        OnboardingButton(
          label: 'onboarding.guest_login'.tr(),
          onPressed: onGuest,
          variant: OnboardingButtonVariant.welcomeGuest,
        ),
      ],
    );
  }
}
