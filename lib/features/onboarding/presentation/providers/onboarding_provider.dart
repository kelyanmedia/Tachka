import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../auth/presentation/providers/auth_session_provider.dart';

const _onboardingCompletedKey = 'onboarding_completed';

/// TEMP TEST — always open from onboarding.
/// Set to `false` for release / when user says «test tugadi».
const kForceOnboardingForTest = false;

final onboardingScreenProvider = StateProvider<int>((ref) => 0);

final onboardingCompletedProvider = StateProvider<bool>((ref) => false);

final onboardingBootstrapProvider = FutureProvider<void>((ref) async {
  if (kForceOnboardingForTest) {
    // Every cold start begins on onboarding, even if prefs/auth say otherwise.
    ref.read(onboardingCompletedProvider.notifier).state = false;
    ref.read(onboardingScreenProvider.notifier).state = 0;
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  final completed = prefs.getBool(_onboardingCompletedKey) ?? false;
  ref.read(onboardingCompletedProvider.notifier).state = completed;
});

Future<void> persistOnboardingCompleted() async {
  if (kForceOnboardingForTest) {
    // Don't persist during test mode — next launch must show onboarding again.
    return;
  }
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_onboardingCompletedKey, true);
}

Future<void> markOnboardingCompleted(Ref ref) async {
  await persistOnboardingCompleted();
  ref.read(onboardingCompletedProvider.notifier).state = true;
}

/// Keeps onboarding completion in sync whenever the user authenticates.
final onboardingAuthSyncProvider = Provider<void>((ref) {
  ref.listen<AuthSession>(authSessionProvider, (previous, next) {
    if (kForceOnboardingForTest) {
      return;
    }

    if (!next.isAuthenticated) {
      return;
    }

    if (ref.read(onboardingCompletedProvider)) {
      return;
    }

    persistOnboardingCompleted().then((_) {
      ref.read(onboardingCompletedProvider.notifier).state = true;
    });
  });
});
