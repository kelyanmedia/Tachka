class ResetPasswordRequest {
  const ResetPasswordRequest({
    required this.phone,
    required this.code,
    required this.password,
    required this.passwordConfirmation,
  });

  final String phone;
  final String code;
  final String password;
  final String passwordConfirmation;

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'code': code,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };
}
