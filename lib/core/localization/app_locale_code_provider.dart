import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App UI language code (`ru` / `uz` / `en`) used for Accept-Language
/// and LocalizedText resolution outside BuildContext.
final appLocaleCodeProvider = StateProvider<String>((ref) => 'ru');

const _easyLocalizationLocaleKey = 'locale';

Future<void> bootstrapAppLocaleCode(Ref ref) async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_easyLocalizationLocaleKey)?.trim() ?? '';
  final code = saved.split('_').first.split('-').first.toLowerCase();
  if (code == 'ru' || code == 'uz' || code == 'en') {
    ref.read(appLocaleCodeProvider.notifier).state = code;
  }
}

void setAppLocaleCode(WidgetRef ref, String languageCode) {
  final code = languageCode.trim().toLowerCase();
  if (code.isEmpty) return;
  ref.read(appLocaleCodeProvider.notifier).state = code;
}
