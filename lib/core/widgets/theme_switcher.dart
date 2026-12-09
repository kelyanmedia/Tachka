import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_palette.dart';
import '../../app/theme/app_text_styles.dart';
import '../../app/theme/theme_mode_notifier.dart';
import '../../app/theme/theme_switch_host.dart';

class ThemeSwitcher extends ConsumerWidget {
  const ThemeSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final isDark = ThemeModeNotifier.resolvesDark(themeMode);
    final palette = context.palette;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerUp: (event) => _switchTheme(context, ref, event.position),
      child: IgnorePointer(
        child: Switch(
          value: isDark,
          onChanged: (_) {},
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          activeThumbColor: palette.accent,
          activeTrackColor: palette.accent.withValues(alpha: 0.45),
          inactiveThumbColor: AppColors.white,
          inactiveTrackColor: AppColors.grey300,
        ),
      ),
    );
  }
}

class ProfileThemeToggle extends ConsumerWidget {
  const ProfileThemeToggle({super.key});

  static const iconSize = 24.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final themeMode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final isDark = ThemeModeNotifier.resolvesDark(themeMode);
    final titleColor = palette.title;
    final subtitleColor = isDarkTheme ? palette.body : AppColors.grey500;
    final leadingColor = isDarkTheme ? AppColors.white : AppColors.grey700;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) =>
                  _switchTheme(context, ref, details.globalPosition),
              child: Row(
                children: [
                  SizedBox(
                    width: iconSize,
                    height: iconSize,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: AppThemeAnimation.duration,
                        switchInCurve: AppThemeAnimation.curve,
                        switchOutCurve: AppThemeAnimation.curve,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Icon(
                          isDark
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          key: ValueKey(isDark),
                          size: iconSize,
                          color: leadingColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'profile.dark_mode'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: _textHeightBehavior,
                          style: AppTextStyles.h6.copyWith(
                            height: 1,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'profile.dark_mode_subtitle'.tr(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: _textHeightBehavior,
                          style: AppTextStyles.caption.copyWith(
                            height: 1,
                            color: subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          const ThemeSwitcher(),
        ],
      ),
    );
  }
}

void _switchTheme(BuildContext context, WidgetRef ref, Offset origin) {
  void apply() {
    ref.read(themeModeProvider.notifier).toggle();
  }

  final host = ThemeSwitchHost.of(context);
  if (host == null) {
    apply();
    return;
  }
  host.switchTheme(origin: origin, apply: apply);
}
