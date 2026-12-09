import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_navigator.dart';
import '../../../../app/router/route_names.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';

class CartAuthRequiredException implements Exception {
  const CartAuthRequiredException();
}

Future<bool> requireCartAuth(
  BuildContext context,
  WidgetRef ref, {
  bool closeModal = false,
}) async {
  if (!ref.read(authSessionProvider).isGuest) return true;
  await openLoginForGuest(context, closeModal: closeModal);
  return false;
}

Future<void> openLoginForGuest(
  BuildContext context, {
  bool closeModal = false,
}) async {
  if (closeModal && context.mounted) {
    final navigator = Navigator.of(context, rootNavigator: true);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  final navContext = rootNavigatorKey.currentContext;
  if (navContext == null || !navContext.mounted) return;
  await navContext.push(RouteNames.login);
}
