import 'auth_user.dart';

class RegisterResponse {
  const RegisterResponse({
    required this.message,
    required this.token,
    required this.user,
    this.debugCode,
  });

  final String message;
  final String token;
  final AuthUser user;
  final String? debugCode;

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final debugCode = data['debug_code'] as String?;

    return RegisterResponse(
      message: json['message'] as String? ?? '',
      token: data['token'] as String? ?? '',
      user: AuthUser.fromJson(
        data['user'] as Map<String, dynamic>? ?? {},
      ),
      debugCode: debugCode != null && debugCode.isNotEmpty ? debugCode : null,
    );
  }
}

class RegisterResult {
  const RegisterResult({
    required this.statusCode,
    required this.response,
  });

  final int statusCode;
  final RegisterResponse response;

  bool get smsSent => statusCode == 202;

  bool get authorized => statusCode == 200 && response.token.isNotEmpty;
}
