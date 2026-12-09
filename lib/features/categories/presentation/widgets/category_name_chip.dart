import 'package:flutter/material.dart';

import '../../../../core/widgets/app_filter_chip.dart';

/// Category / volume tab — Figma chip (40×Hug, r16, grey200 border, grey600 text).
class CategoryNameChip extends StatelessWidget {
  const CategoryNameChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.hugContent = true,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  /// When false, chip stretches to the full width of its parent.
  /// When true, width follows the label (Wrap / flowing rows).
  final bool hugContent;

  static const height = AppFilterChip.height;
  static const borderRadius = AppFilterChip.borderRadius;
  static const chipGap = AppFilterChip.chipGap;

  @override
  Widget build(BuildContext context) {
    final chip = AppFilterChip(
      label: label,
      isSelected: isSelected,
      onTap: onTap,
      expand: !hugContent,
    );

    if (hugContent) {
      return chip;
    }

    return SizedBox(
      width: double.infinity,
      child: chip,
    );
  }
}
