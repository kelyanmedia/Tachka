import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';

class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel({super.key, required this.labelKey});

  final String labelKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        labelKey.tr(),
        style: AppTextStyles.fieldLabelOn(context).copyWith(
          fontFamily: Theme.of(context).platform == TargetPlatform.iOS
              ? '.SF Pro Text'
              : null,
        ),
      ),
    );
  }
}
