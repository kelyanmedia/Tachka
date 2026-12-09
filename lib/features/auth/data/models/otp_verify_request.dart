class OtpVerifyRequest {
  const OtpVerifyRequest({
    required this.phone,
    required this.code,
    required this.name,
  });

  final String phone;
  final String code;
  final String name;

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'code': code,
        'name': name,
      };
}
