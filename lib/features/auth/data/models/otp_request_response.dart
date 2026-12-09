class OtpRequestResponse {
  const OtpRequestResponse({
    required this.message,
    required this.phone,
    this.debugCode,
  });

  final String message;
  final String phone;
  final String? debugCode;

  factory OtpRequestResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};

    return OtpRequestResponse(
      message: json['message'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      debugCode: data['debug_code'] as String?,
    );
  }
}
