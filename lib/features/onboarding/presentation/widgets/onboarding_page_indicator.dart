import 'package:flutter/material.dart';

import '../theme/onboarding_theme.dart';

class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
  });

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          width: isActive ? 34 : 17,
          height: isActive ? 7 : 8,
          decoration: BoxDecoration(
            color: isActive
                ? OnboardingTheme.indicatorActive(context)
                : OnboardingTheme.indicatorInactive(context),
            borderRadius: BorderRadius.circular(70),
          ),
        );
      }),
    );
  }
}
