import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/storage/token_storage.dart';

class AuthSession {
  const AuthSession.guest()
      : isAuthenticated = false,
        userName = null;

  const AuthSession.authenticated({required this.userName})
      : isAuthenticated = true;

  final bool isAuthenticated;
  final String? userName;

  bool get isGuest => !isAuthenticated;
}

final authSessionProvider = StateProvider<AuthSession>(
  (ref) => const AuthSession.guest(),
);

final pendingRegistrationSuccessProvider = StateProvider<bool>((ref) => false);

final showRegistrationSuccessBannerProvider = StateProvider<bool>((ref) => false);

Future<void> applyAuthenticatedSession({
  required StateController<AuthSession> session,
  required TokenStorage storage,
  required String? userName,
}) async {
  final name = userName?.trim() ?? '';
  session.state = AuthSession.authenticated(
    userName: name.isEmpty ? null : name,
  );
  if (name.isNotEmpty) {
    await storage.writeCachedUserName(name);
  }
}
