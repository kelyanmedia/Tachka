import 'package:carpro_uz/features/auth/data/models/message_response.dart';
import 'package:carpro_uz/features/auth/data/models/reset_password_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ResetPasswordRequest serializes /v1/auth/reset-password body', () {
    expect(
      const ResetPasswordRequest(
        phone: '+998901234567',
        code: '123456',
        password: 'secret12',
        passwordConfirmation: 'secret12',
      ).toJson(),
      {
        'phone': '+998901234567',
        'code': '123456',
        'password': 'secret12',
        'password_confirmation': 'secret12',
      },
    );
  });

  test('MessageResponse parses reset-password response', () {
    final response = MessageResponse.fromJson({
      'message': 'Пароль успешно изменён',
    });

    expect(response.message, 'Пароль успешно изменён');
  });
}
