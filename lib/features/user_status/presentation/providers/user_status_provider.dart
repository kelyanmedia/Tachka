import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../data/models/user_status.dart';
import '../../data/user_status_api.dart';
import '../../data/user_status_repository.dart';

final userStatusApiProvider = Provider<UserStatusApi>((ref) {
  return UserStatusApi(ref.watch(dioProvider));
});

final userStatusRepositoryProvider = Provider<UserStatusRepository>((ref) {
  return UserStatusRepository(ref.watch(userStatusApiProvider));
});

final userStatusProvider = FutureProvider<UserStatus?>((ref) async {
  final session = ref.watch(authSessionProvider);
  if (session.isGuest) {
    return null;
  }

  try {
    final status =
        await ref.read(userStatusRepositoryProvider).fetchUserStatus();
    if (kDebugMode) {
      debugPrint(
        '[UserStatus] GET /v1/loyalty/status -> kind=${status.kind.name}, '
        'label="${status.label}"',
      );
    }
    if (status.isVisible) {
      return status;
    }
  } catch (error, stackTrace) {
    if (kDebugMode) {
      debugPrint('[UserStatus] GET /v1/loyalty/status failed: $error');
      debugPrint('$stackTrace');
    }
  }

  return null;
});
