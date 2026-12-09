import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_assets.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../providers/auth_session_provider.dart';

class AuthHeaderLogo extends ConsumerWidget {
  const AuthHeaderLogo({super.key});

  static const width = 90.0;
  static const height = 90.0;
  static const radius = 16.0;

  Future<void> _enterAsGuest(BuildContext context, WidgetRef ref) async {
    await persistOnboardingCompleted();
    ref.read(onboardingCompletedProvider.notifier).state = true;
    ref.read(authSessionProvider.notifier).state = const AuthSession.guest();
    if (!context.mounted) return;
    context.go(RouteNames.home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TapArea(
      onTap: () => _enterAsGuest(context, ref),
      borderRadius: BorderRadius.circular(radius),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: width,
          height: height,
          child: Image.asset(
            ResImages.logoSmall,
            width: width,
            height: height,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
