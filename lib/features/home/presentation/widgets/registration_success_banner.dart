import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/app_success_banner.dart';

class RegistrationSuccessBanner extends StatelessWidget {
  const RegistrationSuccessBanner({
    super.key,
    required this.onClose,
  });

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return AppSuccessBanner(
      title: 'auth.registration_success_title'.tr(),
      subtitle: 'auth.registration_success_subtitle'.tr(),
      onClose: onClose,
    );
  }
}
