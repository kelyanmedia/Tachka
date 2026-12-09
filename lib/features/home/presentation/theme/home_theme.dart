import 'package:flutter/material.dart';

import '../../../../app/theme/app_palette.dart';

abstract final class HomeTheme {
  static AppPalette _palette(BuildContext context) => context.palette;

  static Color priceColor(BuildContext context) => _palette(context).price;

  static Color cardColor(BuildContext context) => _palette(context).surface;

  static Color navBarColor(BuildContext context) {
    return _palette(context).surface;
  }

  static Color guestIconBackground(BuildContext context) =>
      _palette(context).accent;

  static Color navActiveColor(BuildContext context) => _palette(context).accent;

  static Color navInactiveColor(BuildContext context) =>
      _palette(context).subtitle;

  static Color sectionChevronColor(BuildContext context) =>
      navInactiveColor(context);

  static Color searchHintColor(BuildContext context) =>
      _palette(context).subtitle;

  static BoxDecoration cardDecoration(BuildContext context) {
    return _palette(context).cardDecoration();
  }
}
