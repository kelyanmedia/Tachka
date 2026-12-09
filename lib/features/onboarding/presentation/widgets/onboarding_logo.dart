import 'package:flutter/material.dart';

import '../../../../app/theme/app_assets.dart';

class OnboardingLogo extends StatelessWidget {
  const OnboardingLogo({super.key, this.height = 112});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      ResImages.logo,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}
