import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../models/auth_otp_payload.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../widgets/auth_header_logo.dart';
import '../../../../core/network/api_exception.dart';
import '../actions/complete_auth_session.dart';
import '../providers/auth_repository_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../theme/auth_theme.dart';
import '../utils/auth_error_message.dart';
import '../utils/auth_form_validators.dart';
import '../utils/auth_submit_guard.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_field_label.dart';
import '../widgets/auth_keyboard_safe_body.dart';
import '../widgets/auth_language_button.dart';
import '../widgets/auth_password_field.dart';
import '../widgets/auth_phone_field.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_secondary_button.dart';

class AuthorizationScreen extends ConsumerStatefulWidget {
  const AuthorizationScreen({super.key});

  @override
  ConsumerState<AuthorizationScreen> createState() =>
      _AuthorizationScreenState();
}

class _AuthorizationScreenState extends ConsumerState<AuthorizationScreen> {
  late final PhoneController _phoneController;
  final _passwordController = TextEditingController();

  bool _isFormValid = false;
  AuthErrorView? _error;
  final _submitGuard = AuthSubmitGuard();

  @override
  void initState() {
    super.initState();
    _phoneController = PhoneController(
      initialValue: const PhoneNumber(isoCode: IsoCode.UZ, nsn: ''),
    );
    _phoneController.addListener(_validateForm);
    _passwordController.addListener(_validateForm);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validateForm() {
    final valid =
        AuthFormValidators.isPhoneValid(_phoneController.value) &&
        AuthFormValidators.isPasswordValid(_passwordController.text);
    if (valid != _isFormValid) {
      setState(() => _isFormValid = valid);
    }
  }

  Future<void> _onLogin() async {
    if (!_isFormValid || !_submitGuard.tryLock()) return;

    setState(() => _error = null);

    try {
      final phone = _phoneController.value.international;
      final response = await ref
          .read(authRepositoryProvider)
          .login(
            login: phone,
            password: _passwordController.text,
          );

      if (!mounted) return;

      if (response.user.phoneVerified) {
        await completeAuthenticatedLogin(ref, userName: response.user.name);
        await persistOnboardingCompleted();
        if (!mounted) return;
        ref.read(onboardingCompletedProvider.notifier).state = true;
        context.go(RouteNames.home);
        return;
      }

      if (!mounted) return;
      _openOtp(
        phone: response.user.phone.isNotEmpty ? response.user.phone : phone,
        userName: response.user.name,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      _showError(error, phone: _phoneController.value.international);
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

  void _showError(Object error, {String? phone}) {
    final view = describeAuthError(error);
    setState(() => _error = view);
    if (view.isPhoneNotVerified) {
      _openOtp(phone: phone ?? _phoneController.value.international);
    }
  }

  void _openOtp({required String phone, String? userName}) {
    context.push(
      RouteNames.otp,
      extra: AuthOtpPayload(
        phone: phone,
        userName: userName,
        flow: AuthOtpFlow.login,
      ),
    );
  }

  void _onErrorAction() {
    final error = _error;
    if (error == null) return;
    if (error.isInvalidCredentials) {
      context.push(RouteNames.passwordRecovery);
      return;
    }
    if (error.isUserNotFound) {
      context.go(RouteNames.register);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = _submitGuard.inFlight;
    final canSubmit = _isFormValid && !isSubmitting;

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
              'auth.authorization'.tr(),
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w600,
                letterSpacing: -2,
                color: AuthTheme.screenTitleColor(context),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
        form: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthFieldLabel(labelKey: 'auth.phone_number'),
            AuthPhoneField(
              controller: _phoneController,
              onChanged: (_) => _validateForm(),
            ),
            const SizedBox(height: 20),
            const AuthFieldLabel(labelKey: 'auth.enter_password'),
            AuthPasswordField(
              controller: _passwordController,
              onChanged: (_) => _validateForm(),
            ),
            const SizedBox(height: 20),
            if (_error != null) ...[
              AuthErrorBanner(
                error: _error!,
                onAction: _onErrorAction,
              ),
              const SizedBox(height: 16),
            ],
            Center(
              child: TextButton(
                onPressed: isSubmitting
                    ? null
                    : () => context.push(RouteNames.passwordRecovery),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'auth.forgot_password'.tr(),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.button.copyWith(
                    fontFamily: Theme.of(context).platform == TargetPlatform.iOS
                        ? '.SF Pro Text'
                        : null,
                    color: AuthTheme.linkColor(context),
                  ),
                ),
              ),
            ),
          ],
        ),
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthPrimaryButton(
              label: isSubmitting ? 'auth.sending'.tr() : 'auth.login'.tr(),
              enabled: canSubmit,
              onPressed: canSubmit ? _onLogin : null,
            ),
            const SizedBox(height: 16),
            AuthSecondaryButton(
              label: 'auth.sign_up'.tr(),
              onPressed: isSubmitting
                  ? null
                  : () => context.go(RouteNames.register),
            ),
          ],
        ),
      ),
    );
  }
}
