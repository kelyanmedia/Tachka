import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../home/presentation/models/home_models.dart';

extension HomeCategoryItemDisplay on HomeCategoryItem {
  String displayLabel(BuildContext context) {
    final localizedTitle = titleText;
    if (localizedTitle != null && !localizedTitle.isEmpty) {
      return localizedTitle.resolve(
        languageCode: context.locale.languageCode,
      );
    }

    final directName = name;
    if (directName != null && directName.isNotEmpty) {
      if (directName.contains('.')) {
        return directName.tr();
      }
      return directName;
    }

    if (labelKey.isNotEmpty) {
      return labelKey.tr();
    }

    return '';
  }
}
