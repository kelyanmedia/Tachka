import 'package:carpro_uz/features/auth/data/models/otp_request.dart';
import 'package:carpro_uz/features/auth/data/models/otp_request_response.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('OtpRequest serializes phone for forgot-password request', () {
    expect(
      const OtpRequest(phone: '+998901234567').toJson(),
      {'phone': '+998901234567'},
    );
  });

  test('OtpRequestResponse parses /v1/auth/forgot-password response', () {
    final response = OtpRequestResponse.fromJson({
      'message': 'Если аккаунт существует, код сброса пароля отправлен',
      'data': {
        'phone': '+998901234567',
        'debug_code': '123456',
      },
    });

    expect(
      response.message,
      'Если аккаунт существует, код сброса пароля отправлен',
    );
    expect(response.phone, '+998901234567');
    expect(response.debugCode, '123456');
  });
}
