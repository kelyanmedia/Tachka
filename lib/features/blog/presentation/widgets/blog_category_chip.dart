import 'package:flutter/material.dart';

import '../../../../core/widgets/app_filter_chip.dart';

/// Blog category tabs — same Figma spec as [AppFilterChip].
class BlogCategoryChip extends StatelessWidget {
  const BlogCategoryChip({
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

  @override
  Widget build(BuildContext context) {
    return AppFilterChip(
      label: label,
      isSelected: isSelected,
      onTap: onTap,
    );
  }
}
