import 'package:phone_form_field/phone_form_field.dart';

abstract final class AuthFormValidators {
  static bool isPhoneValid(PhoneNumber phone) {
    return phone.isValid(type: PhoneNumberType.mobile);
  }

  static bool isPasswordValid(String password) => password.length >= 6;

  static bool isNameValid(String name) => name.trim().length >= 2;

  static bool isEmailValid(String email) {
    final value = email.trim();
    if (value.isEmpty) return false;
    return RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value);
  }

  static bool doPasswordsMatch(String password, String confirmPassword) {
    return password.isNotEmpty && password == confirmPassword;
  }

  static const smsCodeLength = 6;

  static bool isSmsCodeValid(String code) => code.length == smsCodeLength;
}
