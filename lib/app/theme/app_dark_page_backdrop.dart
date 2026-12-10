import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_palette.dart';

/// Global dark-mode page backdrop: Grey 900 `#333333`.
class AppDarkPageBackdrop extends StatelessWidget {
  const AppDarkPageBackdrop({super.key});

  static const backgroundColor = AppColors.grey900;

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(color: backgroundColor);
  }
}

/// Opaque page root so edge / rubber-band swipe does not reveal the previous
/// route (e.g. bottom nav) through transparent scaffolds.
class AppDarkPageShell extends StatelessWidget {
  const AppDarkPageShell({
    super.key,
    required this.child,
    @Deprecated('Logo watermark removed; kept for call-site compatibility.')
    this.showLogo = true,
  });

  final Widget child;
  final bool showLogo;

  /// Opaque page background for the current theme.
  static Color fillOf(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? AppDarkPageBackdrop.backgroundColor : context.scaffoldFill;
  }

  @override
  Widget build(BuildContext context) {
    final fill = fillOf(context);
    final theme = Theme.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: fill),
        Theme(
          data: theme.copyWith(
            scaffoldBackgroundColor: Colors.transparent,
            canvasColor: Colors.transparent,
          ),
          child: child,
        ),
      ],
    );
  }
}
