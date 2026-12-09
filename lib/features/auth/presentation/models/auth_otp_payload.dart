enum AuthOtpFlow {
  login,
  registration,
  passwordRecovery,
}

class AuthOtpPayload {
  const AuthOtpPayload({
    required this.phone,
    this.userName,
    this.flow = AuthOtpFlow.login,
    this.otpAlreadyRequested = false,
    this.debugCode,
    this.password,
    this.email,
  });

  final String phone;
  final String? userName;
  final AuthOtpFlow flow;
  final bool otpAlreadyRequested;
  final String? debugCode;
  final String? password;
  final String? email;
}
