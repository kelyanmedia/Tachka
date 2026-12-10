import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../core/network/api_exception.dart';
import '../../../checkout/presentation/widgets/checkout_input_field.dart';
import '../../../checkout/presentation/widgets/checkout_phone_field.dart';
import '../../../profile/presentation/providers/user_profile_provider.dart';
import '../providers/newsletter_provider.dart';

class NewsletterSubscribeCard extends ConsumerStatefulWidget {
  const NewsletterSubscribeCard({super.key});

  static const accentColor = Color(0xFFC09360);
  static const cardRadius = 16.0;
  static const fieldRadius = 12.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  ConsumerState<NewsletterSubscribeCard> createState() =>
      _NewsletterSubscribeCardState();
}

class _NewsletterSubscribeCardState
    extends ConsumerState<NewsletterSubscribeCard> {
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _emailController = TextEditingController(text: profile.email);
    _phoneController = TextEditingController(text: profile.phone);
  }

  void _hydrateFromProfile() {
    final profile = ref.read(userProfileProvider);
    if (_emailController.text.trim().isEmpty && profile.email.isNotEmpty) {
      _emailController.text = profile.email;
    }
    if (_phoneController.text.trim().isEmpty && profile.phone.isNotEmpty) {
      _phoneController.text = profile.phone;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();

    if (email.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('newsletter.fill_all'.tr())),
      );
      return;
    }

    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('newsletter.invalid_email'.tr())),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final message = await subscribeToNewsletter(
        ref,
        email: email,
        phone: phone,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message.isNotEmpty ? message : 'newsletter.success'.tr(),
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('auth.request_failed'.tr())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    ref.listen(remoteUserProfileProvider, (previous, next) {
      if (next.hasValue) _hydrateFromProfile();
    });

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.chipBackground,
        borderRadius: BorderRadius.circular(NewsletterSubscribeCard.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'newsletter.title'.tr(),
            textHeightBehavior: NewsletterSubscribeCard._textHeightBehavior,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
              height: 1.2,
              color: palette.title,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'newsletter.subtitle'.tr(),
            textHeightBehavior: NewsletterSubscribeCard._textHeightBehavior,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
              height: 1.3,
              color: palette.subtitle,
            ),
          ),
          const SizedBox(height: 16),
          CheckoutInputField(
            label: 'auth.email'.tr(),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          CheckoutPhoneField(
            label: 'auth.phone_number'.tr(),
            controller: _phoneController,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: AppPrimaryButton(
              label: 'newsletter.subscribe'.tr(),
              enabled: !_isSubmitting,
              onPressed: _submit,
              fontSize: 16,
              child: _isSubmitting
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.black
                            : Colors.white,
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
