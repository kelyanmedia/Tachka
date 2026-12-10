import 'package:easy_localization/easy_localization.dart';

import '../../../../core/network/api_exception.dart';

enum AuthErrorKind {
  invalidCredentials,
  phoneTaken,
  phoneNotVerified,
  otpMismatch,
  tooManyAttempts,
  userNotFound,
  accountBlocked,
  otpNotSent,
  network,
  timeout,
  generic,
}

class AuthErrorView {
  const AuthErrorView({
    required this.kind,
    required this.message,
    this.actionLabelKey,
  });

  final AuthErrorKind kind;
  final String message;
  final String? actionLabelKey;

  bool get isPhoneTaken => kind == AuthErrorKind.phoneTaken;

  bool get isPhoneNotVerified => kind == AuthErrorKind.phoneNotVerified;

  bool get isInvalidCredentials => kind == AuthErrorKind.invalidCredentials;

  bool get isUserNotFound => kind == AuthErrorKind.userNotFound;
}

AuthErrorKind classifyAuthError(Object error) {
  if (error is! ApiException) return AuthErrorKind.generic;

  final code = (error.errorCode ?? '').trim().toLowerCase();
  final blob = _blob(error);

  if (error.isTooManyAttempts ||
      code == 'too_many_attempts' ||
      code == 'throttle' ||
      code == 'rate_limited') {
    return AuthErrorKind.tooManyAttempts;
  }

  if (error.isInvalidCredentials ||
      code == 'invalid_credentials' ||
      blob.contains('неверный логин') ||
      blob.contains('неверный пароль') ||
      blob.contains('invalid credentials')) {
    return AuthErrorKind.invalidCredentials;
  }

  if (_isPhoneTaken(code, blob, error.fieldErrors)) {
    return AuthErrorKind.phoneTaken;
  }

  if (_isPhoneNotVerified(code, blob)) {
    return AuthErrorKind.phoneNotVerified;
  }

  if (error.isOtpMismatch ||
      code == 'otp_mismatch' ||
      blob.contains('истёкший код') ||
      blob.contains('неверный или истёкш')) {
    return AuthErrorKind.otpMismatch;
  }

  if (code == 'user_not_found' ||
      blob.contains('аккаунт не найден') ||
      blob.contains('user not found')) {
    return AuthErrorKind.userNotFound;
  }

  if (code == 'account_blocked' ||
      code == 'user_blocked' ||
      code == 'user_banned' ||
      blob.contains('заблокирован')) {
    return AuthErrorKind.accountBlocked;
  }

  if (code == 'otp_send_failed' ||
      code == 'sms_failed' ||
      (blob.contains('не удалось отправить') && blob.contains('sms'))) {
    return AuthErrorKind.otpNotSent;
  }

  if (error.statusCode == null &&
      (blob.contains('connection timeout') || blob.contains('timeout'))) {
    return AuthErrorKind.timeout;
  }

  if (error.statusCode == null &&
      (blob.contains('cannot reach server') ||
          blob.contains('connection error') ||
          blob.contains('socket'))) {
    return AuthErrorKind.network;
  }

  return AuthErrorKind.generic;
}

AuthErrorView describeAuthError(Object error) {
  final kind = classifyAuthError(error);
  final apiMessage = error is ApiException ? error.message.trim() : '';

  switch (kind) {
    case AuthErrorKind.tooManyAttempts:
      return AuthErrorView(
        kind: kind,
        message: 'auth.too_many_attempts'.tr(),
      );
    case AuthErrorKind.invalidCredentials:
      return AuthErrorView(
        kind: kind,
        message: 'auth.invalid_credentials'.tr(),
        actionLabelKey: 'auth.forgot_password',
      );
    case AuthErrorKind.phoneTaken:
      return AuthErrorView(
        kind: kind,
        message: 'auth.phone_taken'.tr(),
        actionLabelKey: 'auth.login',
      );
    case AuthErrorKind.phoneNotVerified:
      return AuthErrorView(
        kind: kind,
        message: 'auth.phone_not_verified'.tr(),
      );
    case AuthErrorKind.otpMismatch:
      return AuthErrorView(
        kind: kind,
        message: 'auth.otp_mismatch'.tr(),
      );
    case AuthErrorKind.userNotFound:
      return AuthErrorView(
        kind: kind,
        message: 'auth.user_not_found'.tr(),
        actionLabelKey: 'auth.sign_up',
      );
    case AuthErrorKind.accountBlocked:
      return AuthErrorView(
        kind: kind,
        message: 'auth.account_blocked'.tr(),
      );
    case AuthErrorKind.otpNotSent:
      return AuthErrorView(
        kind: kind,
        message: 'auth.otp_not_sent'.tr(),
      );
    case AuthErrorKind.timeout:
      return AuthErrorView(
        kind: kind,
        message: 'auth.timeout'.tr(),
      );
    case AuthErrorKind.network:
      return AuthErrorView(
        kind: kind,
        message: 'auth.network'.tr(),
      );
    case AuthErrorKind.generic:
      return AuthErrorView(
        kind: kind,
        message: _looksUserFacing(apiMessage)
            ? apiMessage
            : 'auth.request_failed'.tr(),
      );
  }
}

String _blob(ApiException error) {
  final fields = error.fieldErrors.values.join(' ');
  return '${error.message} $fields ${error.errorCode ?? ''}'.toLowerCase();
}

bool _isPhoneTaken(
  String code,
  String blob,
  Map<String, String> fieldErrors,
) {
  if (code == 'phone_taken' ||
      code == 'user_exists' ||
      code == 'phone_already_registered') {
    return true;
  }
  final phone =
      (fieldErrors['phone'] ?? fieldErrors['login'] ?? '').toLowerCase();
  final text = '$blob $phone';
  return text.contains('уже зарегистр') ||
      text.contains('already been taken') ||
      text.contains('already registered') ||
      text.contains('allaqachon ro');
}

bool _isPhoneNotVerified(String code, String blob) {
  return code == 'phone_not_verified' ||
      code == 'unverified' ||
      code == 'phone_unverified' ||
      code == 'phone_verification_required' ||
      code == 'verification_required' ||
      blob.contains('не подтвержд') ||
      // Server login reply: «Подтвердите номер телефона через SMS».
      blob.contains('подтвердите номер') ||
      blob.contains('подтвердите телефон') ||
      blob.contains('tasdiqlanmagan') ||
      blob.contains('raqamingizni tasdiqlang') ||
      blob.contains('raqamni tasdiqlang') ||
      blob.contains('not verified') ||
      blob.contains('verify your phone') ||
      blob.contains('verify phone');
}

bool _looksUserFacing(String message) {
  if (message.length < 4) return false;
  if (RegExp(r'[A-Za-z]{3,}').hasMatch(message) &&
      !RegExp(r'[А-Яа-яЁёЎўҚқҒғҲҳ]').hasMatch(message)) {
    return false;
  }
  return true;
}
