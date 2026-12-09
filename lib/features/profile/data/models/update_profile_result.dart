import 'remote_user_profile.dart';

class UpdateProfileResult {
  const UpdateProfileResult({
    required this.profile,
    required this.message,
  });

  final RemoteUserProfile profile;
  final String message;

  factory UpdateProfileResult.fromResponse(Map<String, dynamic> json) {
    return UpdateProfileResult(
      profile: RemoteUserProfile.fromResponse(json),
      message: (json['message'] ?? '').toString().trim(),
    );
  }
}
