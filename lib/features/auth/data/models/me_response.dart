import 'auth_user.dart';

class MeResponse {
  const MeResponse({required this.user});

  final AuthUser user;

  factory MeResponse.fromJson(Map<String, dynamic> json) {
    return MeResponse(
      user: AuthUser.fromJson(
        json['data'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}
