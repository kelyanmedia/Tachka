import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class HomeProductImageIndicator extends StatelessWidget {
  const HomeProductImageIndicator({
    super.key,
    required this.count,
    required this.activeIndex,
    required this.isOnDarkBackground,
  });

  final int count;
  final int activeIndex;
  final bool isOnDarkBackground;

  static const barWidth = 35.5;
  static const barHeight = 4.04;
  static const barRadius = 60.0;
  static const barSpacing = 3.0;

  @override
  Widget build(BuildContext context) {
    if (count < 2) {
      return const SizedBox.shrink();
    }

    final activeColor =
        isOnDarkBackground ? AppColors.white : AppColors.black;
    const inactiveColor = AppColors.grey300;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final isActive = index == activeIndex;
        return Padding(
          padding: EdgeInsets.only(left: index == 0 ? 0 : barSpacing),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: barWidth,
            height: barHeight,
            decoration: BoxDecoration(
              color: isActive ? activeColor : inactiveColor,
              borderRadius: BorderRadius.circular(barRadius),
            ),
          ),
        );
      }),
    );
  }
}
