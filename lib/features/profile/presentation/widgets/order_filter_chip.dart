import 'package:flutter/material.dart';

import '../../../../core/widgets/app_filter_chip.dart';

/// My Orders filter tabs — same Figma spec as [AppFilterChip].
class OrderFilterChip extends StatelessWidget {
  const OrderFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  static const height = AppFilterChip.height;
  static const borderRadius = AppFilterChip.borderRadius;
  static const chipGap = AppFilterChip.chipGap;
  static const horizontalPadding = AppFilterChip.horizontalPadding;
  static const verticalPadding = AppFilterChip.verticalPadding;
  static const borderWidth = AppFilterChip.borderWidth;
  static const unselectedBorder = AppFilterChip.unselectedBorderLight;
  static const unselectedText = AppFilterChip.unselectedTextLight;
  static const selectedBackground = AppFilterChip.selectedBackgroundLight;
  static const selectedText = AppFilterChip.selectedTextLight;

  @override
  Widget build(BuildContext context) {
    return AppFilterChip(
      label: label,
      isSelected: isSelected,
      onTap: onTap,
    );
  }
}
