class RegisterRequest {
  const RegisterRequest({
    required this.name,
    required this.phone,
    required this.password,
    this.email,
    this.code,
  });

  final String name;
  final String phone;
  final String password;
  final String? email;
  final String? code;

  Map<String, dynamic> toJson() {
    final trimmedEmail = email?.trim() ?? '';
    final trimmedCode = code?.trim() ?? '';

    return {
      'name': name,
      'phone': phone,
      'password': password,
      if (trimmedEmail.isNotEmpty) 'email': trimmedEmail,
      if (trimmedCode.isNotEmpty) 'code': trimmedCode,
    };
  }
}
