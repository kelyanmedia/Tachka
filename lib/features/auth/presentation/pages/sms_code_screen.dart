import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../widgets/auth_header_logo.dart';
import '../../../../core/network/api_exception.dart';
import '../actions/complete_auth_session.dart';
import '../models/auth_otp_payload.dart';
import '../models/reset_password_payload.dart';
import '../../data/models/register_response.dart';
import '../providers/auth_repository_provider.dart';
import '../providers/auth_session_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../theme/auth_theme.dart';
import '../utils/auth_error_message.dart';
import '../utils/auth_form_validators.dart';
import '../utils/auth_submit_guard.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_keyboard_safe_body.dart';
import '../widgets/auth_language_button.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_secondary_button.dart';
import '../widgets/auth_sms_code_input.dart';

class SmsCodeScreen extends ConsumerStatefulWidget {
  const SmsCodeScreen({
    super.key,
    required this.phone,
    this.userName,
    this.flow = AuthOtpFlow.login,
    this.otpAlreadyRequested = false,
    this.initialDebugCode,
    this.password,
    this.email,
  });

  final String phone;
  final String? userName;
  final AuthOtpFlow flow;
  final bool otpAlreadyRequested;
  final String? initialDebugCode;
  final String? password;
  final String? email;

  @override
  ConsumerState<SmsCodeScreen> createState() => _SmsCodeScreenState();
}

class _SmsCodeScreenState extends ConsumerState<SmsCodeScreen> {
  static const _resendSeconds = 30;

  String _code = '';
  int _secondsLeft = _resendSeconds;
  Timer? _timer;
  bool _isResending = false;
  bool _otpSent = false;
  AuthErrorView? _error;
  String? _debugCode;
  final _otpGuard = AuthSubmitGuard();
  final _submitGuard = AuthSubmitGuard();

  bool get _isRequestingOtp => _otpGuard.inFlight && !_isResending;
  bool get _isVerifying => _submitGuard.inFlight;

  bool get _canResend =>
      _secondsLeft == 0 && !_otpGuard.inFlight && !_submitGuard.inFlight;
  bool get _isCodeValid => AuthFormValidators.isSmsCodeValid(_code);

  String get _primaryLabel {
    return switch (widget.flow) {
      AuthOtpFlow.login => 'auth.login'.tr(),
      AuthOtpFlow.registration || AuthOtpFlow.passwordRecovery =>
        'auth.confirm'.tr(),
    };
  }

  String get _secondaryLabel {
    return switch (widget.flow) {
      AuthOtpFlow.login => 'auth.sign_up'.tr(),
      AuthOtpFlow.registration || AuthOtpFlow.passwordRecovery =>
        'auth.login'.tr(),
    };
  }

  void _onSecondary() {
    if (widget.flow == AuthOtpFlow.login) {
      context.go(RouteNames.register);
      return;
    }
    context.go(RouteNames.login);
  }

  @override
  void initState() {
    super.initState();
    _debugCode = widget.initialDebugCode;
    _otpSent = widget.otpAlreadyRequested;
    _startTimer();
    if (!widget.otpAlreadyRequested) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _requestOtp(isInitial: true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  Future<void> _requestOtp({required bool isInitial}) async {
    if (!_otpGuard.tryLock()) return;

    setState(() {
      _isResending = !isInitial;
    });

    try {
      final String? debugCode;
      if (widget.flow == AuthOtpFlow.registration) {
        final result = await _submitRegistration();
        if (!mounted || result == null) return;
        if (result.authorized) {
          await _finishRegistration(result);
          return;
        }
        if (!result.smsSent) {
          final message = result.response.message.trim();
          setState(() {
            _otpSent = false;
            _error = AuthErrorView(
              kind: AuthErrorKind.otpNotSent,
              message: message.isNotEmpty
                  ? message
                  : 'auth.otp_not_sent'.tr(),
            );
          });
          return;
        }
        debugCode = result.response.debugCode;
      } else {
        final response = widget.flow == AuthOtpFlow.passwordRecovery
            ? await ref
                  .read(authRepositoryProvider)
                  .forgotPassword(phone: widget.phone)
            : await ref
                  .read(authRepositoryProvider)
                  .requestOtp(phone: widget.phone);
        if (!mounted) return;
        debugCode = response.debugCode;
      }

      setState(() {
        _debugCode = debugCode;
        _otpSent = true;
        _error = null;
      });

      if (!isInitial) {
        _startTimer();
      }

      if (kDebugMode && debugCode != null && debugCode.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Debug OTP: $debugCode'),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      _showError(error, otpFailed: true);
    } catch (error) {
      if (!mounted) return;
      _showError(error, otpFailed: true);
    } finally {
      _otpGuard.unlock();
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  void _onResend() {
    if (!_canResend) return;
    _requestOtp(isInitial: false);
  }

  Future<void> _onSubmit() async {
    if (!_isCodeValid || !_submitGuard.tryLock()) return;

    setState(() {});

    if (widget.flow == AuthOtpFlow.passwordRecovery) {
      try {
        context.push(
          RouteNames.resetPassword,
          extra: ResetPasswordPayload(phone: widget.phone, code: _code),
        );
      } finally {
        _submitGuard.unlock();
        if (mounted) {
          setState(() {});
        }
      }
      return;
    }

    try {
      if (widget.flow == AuthOtpFlow.registration) {
        final result = await _submitRegistration(code: _code);
        if (!mounted || result == null) return;
        if (!result.authorized) {
          final message = result.response.message.trim();
          setState(() {
            _error = AuthErrorView(
              kind: AuthErrorKind.generic,
              message: message.isNotEmpty
                  ? message
                  : 'auth.request_failed'.tr(),
            );
          });
          return;
        }
        await _finishRegistration(result);
        return;
      }

      final response = await ref
          .read(authRepositoryProvider)
          .verifyOtp(
            phone: widget.phone,
            code: _code,
            name: widget.userName?.trim() ?? '',
          );

      if (!mounted) return;

      await completeAuthenticatedLogin(
        ref,
        userName: response.user.name.isNotEmpty
            ? response.user.name
            : 'home.default_user_name'.tr(),
      );

      await persistOnboardingCompleted();
      ref.read(onboardingCompletedProvider.notifier).state = true;
      if (!mounted) return;
      context.go(RouteNames.home);
    } on ApiException catch (error) {
      if (!mounted) return;
      _showError(error);
    } catch (error) {
      if (!mounted) return;
      _showError(error);
    } finally {
      _submitGuard.unlock();
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<RegisterResult?> _submitRegistration({String? code}) {
    final password = widget.password ?? '';
    if (password.isEmpty) {
      setState(() {
        _error = AuthErrorView(
          kind: AuthErrorKind.generic,
          message: 'auth.request_failed'.tr(),
        );
      });
      return Future.value();
    }

    return ref.read(authRepositoryProvider).register(
          name: widget.userName?.trim() ?? '',
          phone: widget.phone,
          password: password,
          email: widget.email,
          code: code,
        );
  }

  Future<void> _finishRegistration(RegisterResult result) async {
    final responseName = result.response.user.name.trim();
    final enteredName = widget.userName?.trim() ?? '';
    await completeAuthenticatedLogin(
      ref,
      userName: responseName.isNotEmpty
          ? responseName
          : (enteredName.isNotEmpty
              ? enteredName
              : 'home.default_user_name'.tr()),
    );
    ref.read(pendingRegistrationSuccessProvider.notifier).state = true;
    await persistOnboardingCompleted();
    ref.read(onboardingCompletedProvider.notifier).state = true;
    if (!mounted) return;
    context.go(RouteNames.home);
  }

  void _showError(Object error, {bool otpFailed = false}) {
    setState(() {
      _error = describeAuthError(error);
      if (otpFailed) {
        _otpSent = false;
      }
    });
  }

  String get _smsStatusText {
    final phone = widget.phone;
    if (!_otpSent && _error != null) {
      return 'auth.sms_failed'.tr();
    }
    if (!_otpSent || _isRequestingOtp) {
      return 'auth.sms_sending'.tr(namedArgs: {'phone': phone});
    }
    return 'auth.sms_description'.tr(namedArgs: {'phone': phone});
  }

  String _formatTimer(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AuthTheme.scaffoldBackground(context),
      body: AuthKeyboardSafeBody(
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [AuthHeaderLogo(), Spacer(), AuthLanguageButton()],
            ),
            const SizedBox(height: 32),
            Text(
              'auth.enter_code'.tr(),
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w600,
                letterSpacing: -2,
                color: AuthTheme.screenTitleColor(context),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _smsStatusText,
              style: TextStyle(
                letterSpacing: 0,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 1.2,
                color: AuthTheme.subtitleColor(context),
              ),
            ),
            if (kDebugMode && _debugCode != null && _debugCode!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Debug code: $_debugCode',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AuthTheme.linkColor(context),
                ),
              ),
            ],
            const SizedBox(height: 28),
          ],
        ),
        form: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthSmsCodeInput(
              onChanged: (value) {
                setState(() => _code = value);
              },
              onCompleted: (_) => _onSubmit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              AuthErrorBanner(error: _error!),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: _canResend
                  ? TextButton(
                      onPressed: _onResend,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        _isResending ? 'auth.sending'.tr() : 'auth.resend'.tr(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: AuthTheme.linkColor(context),
                        ),
                      ),
                    )
                  : Text(
                      _isRequestingOtp
                          ? 'auth.sending'.tr()
                          : 'auth.resend_timer'.tr(
                              namedArgs: {'time': _formatTimer(_secondsLeft)},
                            ),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AuthTheme.linkColor(context),
                      ),
                    ),
            ),
          ],
        ),
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthPrimaryButton(
              label: _isVerifying ? 'auth.sending'.tr() : _primaryLabel,
              enabled:
                  _isCodeValid && !_otpGuard.inFlight && !_submitGuard.inFlight,
              onPressed:
                  _isCodeValid && !_otpGuard.inFlight && !_submitGuard.inFlight
                  ? _onSubmit
                  : null,
            ),
            const SizedBox(height: 16),
            AuthSecondaryButton(
              label: _secondaryLabel,
              onPressed: _submitGuard.inFlight || _otpGuard.inFlight
                  ? null
                  : _onSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
