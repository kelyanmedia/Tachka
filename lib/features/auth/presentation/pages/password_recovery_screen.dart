import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../models/auth_otp_payload.dart';
import '../../../../app/router/route_names.dart';
import '../widgets/auth_header_logo.dart';
import '../../../../core/network/api_exception.dart';
import '../providers/auth_repository_provider.dart';
import '../theme/auth_theme.dart';
import '../utils/auth_error_message.dart';
import '../utils/auth_form_validators.dart';
import '../utils/auth_submit_guard.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_field_label.dart';
import '../widgets/auth_keyboard_safe_body.dart';
import '../widgets/auth_language_button.dart';
import '../widgets/auth_phone_field.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_secondary_button.dart';

class PasswordRecoveryScreen extends ConsumerStatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  ConsumerState<PasswordRecoveryScreen> createState() =>
      _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState
    extends ConsumerState<PasswordRecoveryScreen> {
  late final PhoneController _phoneController;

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
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _validateForm() {
    final valid = AuthFormValidators.isPhoneValid(_phoneController.value);
    if (valid != _isFormValid) {
      setState(() => _isFormValid = valid);
    }
  }

  Future<void> _onRequestCode() async {
    if (!_isFormValid || !_submitGuard.tryLock()) return;

    setState(() => _error = null);

    try {
      final response = await ref
          .read(authRepositoryProvider)
          .forgotPassword(phone: _phoneController.value.international);

      if (!mounted) return;

      context.push(
        RouteNames.otp,
        extra: AuthOtpPayload(
          phone: response.phone.isNotEmpty
              ? response.phone
              : _phoneController.value.international,
          flow: AuthOtpFlow.passwordRecovery,
          otpAlreadyRequested: true,
          debugCode: response.debugCode,
        ),
      );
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
              'auth.recover_password'.tr(),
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
            if (_error != null) ...[
              const SizedBox(height: 20),
              AuthErrorBanner(
                error: _error!,
                onAction: _error!.isUserNotFound
                    ? () => context.go(RouteNames.register)
                    : null,
              ),
            ],
          ],
        ),
        footer: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthPrimaryButton(
              label: isSubmitting
                  ? 'auth.sending'.tr()
                  : 'auth.request_code'.tr(),
              enabled: canSubmit,
              onPressed: canSubmit ? _onRequestCode : null,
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
