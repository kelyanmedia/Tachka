import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';
import '../theme/onboarding_theme.dart';

class OnboardingText extends StatelessWidget {
  const OnboardingText({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.h2.copyWith(
            fontFamily: Theme.of(context).platform == TargetPlatform.iOS
                ? '.SF Pro Display'
                : null,
            color: OnboardingTheme.titleColor(context),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class OnboardingTextSub extends StatelessWidget {
  const OnboardingTextSub({
    super.key,
    required this.description,
  });

  final String description;

  @override
  Widget build(BuildContext context) {
    return Text(
      description,
      textAlign: TextAlign.center,
      style: AppTextStyles.body1.copyWith(
        fontFamily: Theme.of(context).platform == TargetPlatform.iOS
            ? '.SF Pro Text'
            : null,
        color: OnboardingTheme.subtitleColor(context),
      ),
    );
  }
}
