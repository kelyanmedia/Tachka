import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../app/router/app_navigator.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../main/presentation/widgets/main_bottom_nav.dart';

void showCartAddedToast() {
  final context = rootNavigatorKey.currentContext;
  if (context == null) return;

  AppToast.showPill(
    context,
    message: 'cart.added_toast'.tr(),
    bottom: MainBottomNav.overlayExtent(context) + 8,
  );
}
