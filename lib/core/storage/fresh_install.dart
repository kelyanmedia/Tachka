import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _installMarkerKey = 'app_install_marker_v1';
const _onboardingCompletedKey = 'onboarding_completed';

/// Set in [resetSecureStorageOnFreshInstall] before providers start.
/// When true, session restore must not log the user in from leftover Keychain.
bool isFreshAppInstallation = false;

/// iOS Keychain (tokens) survives app delete. SharedPreferences does not.
/// On a true fresh install, drop leftover Keychain data and reset onboarding.
Future<void> resetSecureStorageOnFreshInstall() async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.containsKey(_installMarkerKey)) return;

  final isUpgrade = prefs.getKeys().isNotEmpty;
  if (!isUpgrade) {
    isFreshAppInstallation = true;
    await _clearAllSecureStorage();
    await prefs.remove(_onboardingCompletedKey);
    // Fresh install → Russian UI (ignore device language).
    await prefs.setString('locale', 'ru');
  }

  await prefs.setBool(_installMarkerKey, true);
}

Future<void> _clearAllSecureStorage() async {
  const storage = FlutterSecureStorage();
  await storage.deleteAll();

  // Some OEM builds ignore deleteAll(); remove known auth keys explicitly.
  const knownKeys = [
    'access_token',
    'cached_user_name',
    'guest_token',
    'push_device_id',
    'push_fcm_token',
    'push_pending_unregister_token',
  ];
  for (final key in knownKeys) {
    await storage.delete(key: key);
  }
}
