import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../data/models/remote_user_profile.dart';
import '../../data/models/update_profile_request.dart';
import '../../data/models/update_profile_result.dart';
import '../../data/profile_api.dart';
import '../../data/profile_repository.dart';
import '../models/user_profile.dart';

final profileApiProvider = Provider<ProfileApi>((ref) {
  return ProfileApi(ref.watch(dioProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(profileApiProvider));
});

final remoteUserProfileProvider =
    FutureProvider<RemoteUserProfile?>((ref) async {
  final session = ref.watch(authSessionProvider);
  if (session.isGuest) {
    return null;
  }

  return ref.read(profileRepositoryProvider).fetchProfile();
});

/// Last known profile after a successful mutation / fetch.
/// Kept until logout so UI does not fall back to empty/stale values.
final userProfileOverrideProvider = StateProvider<UserProfile?>((ref) => null);

final userProfileProvider = Provider<UserProfile>((ref) {
  final session = ref.watch(authSessionProvider);
  if (session.isGuest) {
    return const UserProfile();
  }

  final override = ref.watch(userProfileOverrideProvider);
  if (override != null) {
    return override;
  }

  final remote = ref.watch(remoteUserProfileProvider).asData?.value;
  if (remote != null) {
    return remote.toUserProfile();
  }

  return UserProfile(fullName: session.userName ?? '');
});

UserProfile _mergeUpdatedProfile({
  required UpdateProfileRequest request,
  required RemoteUserProfile response,
  required UserProfile previous,
}) {
  final fromRemote = response.toUserProfile();
  return UserProfile(
    fullName:
        fromRemote.fullName.isNotEmpty ? fromRemote.fullName : request.name,
    birthDate: fromRemote.birthDate ?? request.birthday ?? previous.birthDate,
    phone: fromRemote.phone.isNotEmpty ? fromRemote.phone : request.phone,
    email: fromRemote.email.isNotEmpty ? fromRemote.email : request.email,
    avatarPath: fromRemote.avatarPath ?? previous.avatarPath,
  );
}

void _syncSessionName(WidgetRef ref, String name) {
  if (name.isEmpty) return;
  final session = ref.read(authSessionProvider);
  if (!session.isAuthenticated || session.userName == name) return;
  ref.read(authSessionProvider.notifier).state =
      AuthSession.authenticated(userName: name);
  ref.read(tokenStorageProvider).writeCachedUserName(name);
}

/// Standard post-mutation flow:
/// 1) write saved profile into local cache immediately
/// 2) refresh from server and replace cache with fresh data when available
Future<UserProfile> _applyProfileMutation(
  WidgetRef ref, {
  required UserProfile profile,
}) async {
  ref.read(userProfileOverrideProvider.notifier).state = profile;
  _syncSessionName(ref, profile.fullName);

  ref.invalidate(remoteUserProfileProvider);
  try {
    final remote = await ref.read(remoteUserProfileProvider.future);
    if (remote != null) {
      final fresh = remote.toUserProfile();
      // API often returns avatar: null even after a successful upload.
      final merged = UserProfile(
        fullName:
            fresh.fullName.isNotEmpty ? fresh.fullName : profile.fullName,
        birthDate: fresh.birthDate ?? profile.birthDate,
        phone: fresh.phone.isNotEmpty ? fresh.phone : profile.phone,
        email: fresh.email.isNotEmpty ? fresh.email : profile.email,
        avatarPath: fresh.avatarPath ?? profile.avatarPath,
      );
      ref.read(userProfileOverrideProvider.notifier).state = merged;
      _syncSessionName(ref, merged.fullName);
      return merged;
    }
  } catch (_) {
    // Keep optimistic profile if refresh fails.
  }

  return profile;
}

Future<UpdateProfileResult> updateUserProfile(
  WidgetRef ref, {
  required UpdateProfileRequest request,
}) async {
  final previous = ref.read(userProfileProvider);
  final result =
      await ref.read(profileRepositoryProvider).updateProfile(request);

  final profile = _mergeUpdatedProfile(
    request: request,
    response: result.profile,
    previous: previous,
  );
  await _applyProfileMutation(ref, profile: profile);
  return result;
}

Future<UpdateProfileResult> uploadUserAvatar(
  WidgetRef ref, {
  required String filePath,
  String? fileName,
}) async {
  final previous = ref.read(userProfileProvider);
  final result = await ref.read(profileRepositoryProvider).uploadAvatar(
        filePath: filePath,
        fileName: fileName,
      );

  final fromRemote = result.profile.toUserProfile();
  final profile = previous.copyWith(
    fullName:
        fromRemote.fullName.isNotEmpty ? fromRemote.fullName : previous.fullName,
    birthDate: fromRemote.birthDate,
    phone: fromRemote.phone.isNotEmpty ? fromRemote.phone : previous.phone,
    email: fromRemote.email.isNotEmpty ? fromRemote.email : previous.email,
    avatarPath: fromRemote.avatarPath ?? filePath,
  );
  await _applyProfileMutation(ref, profile: profile);
  return result;
}

Future<UpdateProfileResult> deleteUserAvatar(WidgetRef ref) async {
  final previous = ref.read(userProfileProvider);
  final result = await ref.read(profileRepositoryProvider).deleteAvatar();

  final fromRemote = result.profile.toUserProfile();
  final profile = previous.copyWith(
    fullName:
        fromRemote.fullName.isNotEmpty ? fromRemote.fullName : previous.fullName,
    birthDate: fromRemote.birthDate,
    phone: fromRemote.phone.isNotEmpty ? fromRemote.phone : previous.phone,
    email: fromRemote.email.isNotEmpty ? fromRemote.email : previous.email,
    clearAvatarPath: true,
  );
  await _applyProfileMutation(ref, profile: profile);
  return result;
}

void clearUserProfileOverride(WidgetRef ref) {
  ref.read(userProfileOverrideProvider.notifier).state = null;
}
