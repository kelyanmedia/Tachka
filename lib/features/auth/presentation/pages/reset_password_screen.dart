import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
import '../widgets/auth_password_field.dart';
import '../widgets/auth_primary_button.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.phone,
    required this.code,
  });

  final String phone;
  final String code;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isFormValid = false;
  AuthErrorView? _error;
  final _submitGuard = AuthSubmitGuard();

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_validateForm);
    _confirmPasswordController.addListener(_validateForm);
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _validateForm() {
    final valid =
        AuthFormValidators.isPasswordValid(_passwordController.text) &&
        AuthFormValidators.doPasswordsMatch(
          _passwordController.text,
          _confirmPasswordController.text,
        );

    if (valid != _isFormValid) {
      setState(() => _isFormValid = valid);
    }
  }

  Future<void> _onSubmit() async {
    if (!_isFormValid || !_submitGuard.tryLock()) return;

    setState(() => _error = null);

    try {
      final response = await ref
          .read(authRepositoryProvider)
          .resetPassword(
            phone: widget.phone,
            code: widget.code,
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
          );

      if (!mounted) return;

      final message = response.message.isNotEmpty
          ? response.message
          : 'auth.password_reset_success'.tr();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      context.go(RouteNames.login);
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
              'auth.set_new_password'.tr(),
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
              AuthErrorBanner(error: _error!),
            ],
          ],
        ),
        footer: AuthPrimaryButton(
          label: isSubmitting ? 'auth.sending'.tr() : 'auth.confirm'.tr(),
          enabled: canSubmit,
          onPressed: canSubmit ? _onSubmit : null,
        ),
      ),
    );
  }
}
