import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/app_assets.dart';
import '../../app/theme/app_palette.dart';

class SectionArrowIcon extends StatelessWidget {
  const SectionArrowIcon({
    super.key,
    this.size = defaultSize,
    this.color,
  });

  static const defaultSize = 20.0;

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    // Dark: white; light: grey700 (palette.sectionArrow).
    final tint = color ?? context.palette.sectionArrow;
    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.asset(
        ResIcons.profileMenuArrow,
        width: size,
        height: size,
        fit: BoxFit.contain,
        colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.chevron_right_rounded,
            size: size,
            color: tint,
          );
        },
      ),
    );
  }
}
