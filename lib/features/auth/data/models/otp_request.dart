class OtpRequest {
  const OtpRequest({required this.phone});

  final String phone;

  Map<String, dynamic> toJson() => {'phone': phone};
}
