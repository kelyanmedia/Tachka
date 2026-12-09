import 'package:flutter/material.dart';

import '../../../../core/widgets/app_filter_chip.dart';

/// Notifications filter tabs — Figma spec via [AppFilterChip].
class NotificationFilterChip extends StatelessWidget {
  const NotificationFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  static const height = AppFilterChip.height;
  static const chipGap = AppFilterChip.chipGap;

  @override
  Widget build(BuildContext context) {
    return AppFilterChip(
      label: label,
      isSelected: isSelected,
      onTap: onTap,
    );
  }
}
