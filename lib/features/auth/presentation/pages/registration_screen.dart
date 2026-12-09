import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../models/auth_otp_payload.dart';
import '../../../../app/router/route_names.dart';
import '../widgets/auth_header_logo.dart';
import '../../../../core/network/api_exception.dart';
import '../actions/complete_auth_session.dart';
import '../providers/auth_repository_provider.dart';
import '../providers/auth_session_provider.dart';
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
import '../widgets/auth_text_field.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _nameController = TextEditingController();
  late final PhoneController _phoneController;
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isFormValid = false;
  AuthErrorView? _error;
  final _submitGuard = AuthSubmitGuard();

  @override
  void initState() {
    super.initState();
    _phoneController = PhoneController(
      initialValue: const PhoneNumber(isoCode: IsoCode.UZ, nsn: ''),
    );
    _nameController.addListener(_validateForm);
    _phoneController.addListener(_validateForm);
    _passwordController.addListener(_validateForm);
    _confirmPasswordController.addListener(_validateForm);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _validateForm() {
    final valid =
        AuthFormValidators.isNameValid(_nameController.text) &&
        AuthFormValidators.isPhoneValid(_phoneController.value) &&
        AuthFormValidators.isPasswordValid(_passwordController.text) &&
        AuthFormValidators.doPasswordsMatch(
          _passwordController.text,
          _confirmPasswordController.text,
        );
    if (valid != _isFormValid) {
      setState(() => _isFormValid = valid);
    }
  }

  Future<void> _onConfirm() async {
    if (!_isFormValid || !_submitGuard.tryLock()) return;

    setState(() => _error = null);

    try {
      final phone = _phoneController.value.international;
      final name = _nameController.text.trim();
      final password = _passwordController.text;
      final result = await ref.read(authRepositoryProvider).register(
            name: name,
            phone: phone,
            password: password,
          );

      if (!mounted) return;

      if (result.authorized) {
        await completeAuthenticatedLogin(
          ref,
          userName: result.response.user.name.isNotEmpty
              ? result.response.user.name
              : name,
        );
        ref.read(pendingRegistrationSuccessProvider.notifier).state = true;
        await persistOnboardingCompleted();
        if (!mounted) return;
        ref.read(onboardingCompletedProvider.notifier).state = true;
        context.go(RouteNames.home);
        return;
      }

      if (result.smsSent) {
        context.push(
          RouteNames.otp,
          extra: AuthOtpPayload(
            phone: phone,
            userName: name,
            password: password,
            flow: AuthOtpFlow.registration,
            otpAlreadyRequested: true,
            debugCode: result.response.debugCode,
          ),
        );
        return;
      }

      final message = result.response.message.trim();
      setState(() {
        _error = AuthErrorView(
          kind: AuthErrorKind.generic,
          message: message.isNotEmpty ? message : 'auth.request_failed'.tr(),
        );
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = describeAuthError(error));
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = describeAuthError(error));
    } finally {
      _submitGuard.unlock();
      if (mounted) {
        setState(() {});
      }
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
              'auth.registration'.tr(),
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
            const AuthFieldLabel(labelKey: 'auth.name'),
            AuthTextField(
              controller: _nameController,
              onChanged: (_) => _validateForm(),
            ),
            const SizedBox(height: 20),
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
            const AuthFieldLabel(labelKey: 'auth.repeat_password'),
            AuthPasswordField(
              controller: _confirmPasswordController,
              onChanged: (_) => _validateForm(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 20),
              AuthErrorBanner(
                error: _error!,
                onAction: _error!.isPhoneTaken
                    ? () => context.go(RouteNames.login)
                    : null,
              ),
            ],
          ],
        ),
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthPrimaryButton(
              label: isSubmitting ? 'auth.sending'.tr() : 'auth.confirm'.tr(),
              enabled: canSubmit,
              onPressed: canSubmit ? _onConfirm : null,
            ),
            const SizedBox(height: 16),
            AuthSecondaryButton(
              label: 'auth.login'.tr(),
              onPressed: isSubmitting
                  ? null
                  : () => context.go(RouteNames.login),
            ),
          ],
        ),
      ),
    );
  }
}
