import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/app_confirm_dialog.dart';

class CartRemoveConfirmDialog {
  const CartRemoveConfirmDialog._();

  static Future<bool?> show(BuildContext context) {
    return AppConfirmDialog.show(
      context,
      message: 'cart.remove_confirm'.tr(),
    );
  }

  static Future<bool?> showClearAll(BuildContext context) {
    return AppConfirmDialog.show(
      context,
      message: 'cart.clear_confirm'.tr(),
    );
  }
}
