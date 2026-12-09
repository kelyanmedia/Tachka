class ResetPasswordPayload {
  const ResetPasswordPayload({
    required this.phone,
    required this.code,
  });

  final String phone;
  final String code;
}
