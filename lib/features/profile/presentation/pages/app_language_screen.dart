import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/localization/locale_utils.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../widgets/language_option_tile.dart';

class AppLanguageScreen extends StatefulWidget {
  const AppLanguageScreen({super.key});

  static const horizontalPadding = 16.0;
  static const headerToListGap = 16.0;
  static const listItemGap = 8.0;
  static const bottomPanelTopRadius = 40.0;
  static const bottomPanelPadding = 16.0;
  static const saveButtonHeight = 56.0;
  static const saveButtonRadius = 24.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  State<AppLanguageScreen> createState() => _AppLanguageScreenState();
}

class _AppLanguageScreenState extends State<AppLanguageScreen> {
  late String _selectedCode;
  var _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _selectedCode = context.locale.languageCode;
      _initialized = true;
    }
  }

  Future<void> _save() async {
    await context.setLocale(Locale(_selectedCode));
    if (mounted) context.pop();
  }

  Color _pageBackground(AppPalette palette, bool isDark) {
    return isDark ? Colors.transparent : AppColors.grey100;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBackground = _pageBackground(palette, isDark);
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: pageBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(4, topPadding + 4, 16, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppBackButton(
                  onPressed: () => context.pop(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'profile.app_language'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: AppLanguageScreen._textHeightBehavior,
                    style: AppTextStyles.h4.copyWith(
                      color: palette.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppLanguageScreen.horizontalPadding,
                0,
                AppLanguageScreen.horizontalPadding,
                16,
              ),
              itemCount: LocaleUtils.languageOptions.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppLanguageScreen.listItemGap),
              itemBuilder: (context, index) {
                final option = LocaleUtils.languageOptions[index];

                return LanguageOptionTile(
                  label: option.labelKey.tr(),
                  flagIsoCode: option.flagIsoCode,
                  isSelected: _selectedCode == option.code,
                  onTap: () {
                    setState(() => _selectedCode = option.code);
                  },
                );
              },
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: isDark ? palette.chipBackground : AppColors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppLanguageScreen.bottomPanelTopRadius),
              ),
            ),
            padding: EdgeInsets.fromLTRB(
              AppLanguageScreen.bottomPanelPadding,
              AppLanguageScreen.bottomPanelPadding,
              AppLanguageScreen.bottomPanelPadding,
              bottomPadding + AppLanguageScreen.bottomPanelPadding,
            ),
            child: AppPrimaryButton(
              label: 'profile.save'.tr(),
              onPressed: _save,
              height: AppLanguageScreen.saveButtonHeight,
              radius: AppLanguageScreen.saveButtonRadius,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
