import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class AppLanguageOption {
  const AppLanguageOption({
    required this.code,
    required this.labelKey,
    required this.flagIsoCode,
  });

  final String code;
  final String labelKey;
  final String flagIsoCode;
}

abstract final class LocaleUtils {
  static const defaultLocale = Locale('ru');

  static const supportedLocales = [
    Locale('ru'),
    Locale('uz'),
    Locale('en'),
  ];

  static const languageOptions = [
    AppLanguageOption(
      code: 'ru',
      labelKey: 'language.russian',
      flagIsoCode: 'ru',
    ),
    AppLanguageOption(
      code: 'uz',
      labelKey: 'language.uzbek',
      flagIsoCode: 'uz',
    ),
    AppLanguageOption(
      code: 'en',
      labelKey: 'language.english',
      flagIsoCode: 'gb',
    ),
  ];

  static String languageChipLabel(BuildContext context) {
    return context.locale.languageCode.toUpperCase();
  }

  static String currentFlagIsoCode(BuildContext context) {
    final code = context.locale.languageCode;
    for (final option in languageOptions) {
      if (option.code == code) {
        return option.flagIsoCode;
      }
    }
    return languageOptions.first.flagIsoCode;
  }

  static String currentLanguageLabel(BuildContext context) {
    final code = context.locale.languageCode;
    for (final option in languageOptions) {
      if (option.code == code) {
        return option.labelKey.tr();
      }
    }
    return languageOptions.first.labelKey.tr();
  }

  static Future<void> toggleLocale(BuildContext context) async {
    final codes = languageOptions.map((option) => option.code).toList();
    final currentIndex = codes.indexOf(context.locale.languageCode);
    final nextIndex = currentIndex == -1 ? 0 : (currentIndex + 1) %
        codes.length;
    await context.setLocale(Locale(codes[nextIndex]));
  }
}
