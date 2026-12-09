import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_navigator.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../providers/auth_session_provider.dart';
import '../theme/auth_theme.dart';
import '../widgets/auth_circle_widget_button.dart';

class RegistrationSuccessSheet extends ConsumerWidget {
  const RegistrationSuccessSheet({super.key});

  static Future<void> show() {
    final context = rootNavigatorKey.currentContext;
    if (context == null) return Future.value();

    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) => const RegistrationSuccessSheet(),
    );
  }

  void _onContinue(BuildContext context, WidgetRef ref) {
    ref.read(showRegistrationSuccessBannerProvider.notifier).state = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final isIos = Theme.of(context).platform == TargetPlatform.iOS;
    final textHeightBehavior = AuthTheme.registrationSuccessTextHeightBehavior;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AuthTheme.registrationSuccessSheetOuterPadding,
        0,
        AuthTheme.registrationSuccessSheetOuterPadding,
        bottomPadding + AuthTheme.registrationSuccessSheetOuterPadding,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppBottomSheetTheme.backgroundColor(context),
            borderRadius: BorderRadius.circular(
              AuthTheme.registrationSuccessSheetRadius,
            ),
          ),
          child: Padding(
            padding: AuthTheme.registrationSuccessSheetPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  ResImages.productSheetCar,
                  height: AuthTheme.registrationSuccessIllustrationHeight,
                  fit: BoxFit.contain,
                ),
                const SizedBox(
                  height: AuthTheme.registrationSuccessIllustrationToTitle,
                ),
                Text(
                  'auth.registration_success_title'.tr(),
                  textAlign: TextAlign.center,
                  textHeightBehavior: textHeightBehavior,
                  style: AppTextStyles.h2.copyWith(
                    fontFamily: isIos ? '.SF Pro Display' : null,
                    color: context.palette.title,
                  ),
                ),
                const SizedBox(
                  height: AuthTheme.registrationSuccessTitleToSubtitle,
                ),
                Text(
                  'auth.registration_success_subtitle'.tr(),
                  textAlign: TextAlign.center,
                  textHeightBehavior: textHeightBehavior,
                  style: AppTextStyles.body1.copyWith(
                    fontFamily: isIos ? '.SF Pro Text' : null,
                    color: context.palette.body,
                  ),
                ),
                const SizedBox(
                  height: AuthTheme.registrationSuccessSubtitleToButton,
                ),
                AuthCircleWidgetButton(
                  label: 'auth.continue'.tr(),
                  onPressed: () => _onContinue(context, ref),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
