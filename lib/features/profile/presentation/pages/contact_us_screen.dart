import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/app_back_arrow.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_primary_button.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/tap_area.dart';
import '../../../checkout/presentation/widgets/checkout_input_field.dart';
import '../../../checkout/presentation/widgets/checkout_phone_field.dart';
import '../../../checkout/presentation/widgets/checkout_section_card.dart';
import '../../../config/presentation/providers/remote_config_provider.dart';
import '../../../feedback/presentation/providers/feedback_provider.dart';
import '../providers/user_profile_provider.dart';

class ContactUsScreen extends ConsumerStatefulWidget {
  const ContactUsScreen({super.key});

  static const horizontalPadding = 16.0;
  static const fieldBorderRadius = 12.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  ConsumerState<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends ConsumerState<ContactUsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _messageController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _nameController = TextEditingController(text: profile.fullName);
    _phoneController = TextEditingController(text: profile.phone);
    _messageController = TextEditingController();
  }

  void _hydrateFromProfile() {
    final profile = ref.read(userProfileProvider);
    if (_nameController.text.trim().isEmpty && profile.fullName.isNotEmpty) {
      _nameController.text = profile.fullName;
    }
    if (_phoneController.text.trim().isEmpty && profile.phone.isNotEmpty) {
      _phoneController.text = profile.phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final message = _messageController.text.trim();

    if (name.isEmpty || phone.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('profile.contact_fill_all'.tr())),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final responseMessage = await submitFeedback(
        ref,
        name: name,
        phone: phone,
        message: message,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            responseMessage.isNotEmpty
                ? responseMessage
                : 'profile.contact_success'.tr(),
          ),
        ),
      );
      context.pop();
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldFill = isDark ? AppColors.grey900 : AppColors.grey100;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final config = ref.watch(remoteConfigProvider).asData?.value;
    final supportPhone = config?.supportPhone.trim() ?? '';

    ref.listen(remoteUserProfileProvider, (previous, next) {
      if (next.hasValue) _hydrateFromProfile();
    });

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              ContactUsScreen.horizontalPadding,
              topPadding + 8,
              ContactUsScreen.horizontalPadding,
              16,
            ),
            child: Row(
              children: [
                AppBackButton(
                  onPressed: () => context.pop(),
                ),
                Expanded(
                  child: Text(
                    'profile.contact_us'.tr(),
                    textHeightBehavior: ContactUsScreen._textHeightBehavior,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0,
                      height: 1,
                      color: palette.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                0,
                8,
                0,
                bottomPadding + keyboardInset + 24,
              ),
              child: CheckoutSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'profile.contact_us_subtitle'.tr(),
                      textHeightBehavior: ContactUsScreen._textHeightBehavior,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: palette.subtitle,
                      ),
                    ),
                    if (supportPhone.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'profile.contact_support_phone'.tr(),
                        textHeightBehavior:
                            ContactUsScreen._textHeightBehavior,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: palette.subtitle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TapArea(
                        onTap: () {
                          final uri = Uri(
                            scheme: 'tel',
                            path: supportPhone.replaceAll(RegExp(r'[^\d+]'), ''),
                          );
                          launchUrl(uri);
                        },
                        child: Text(
                          supportPhone,
                          textHeightBehavior:
                              ContactUsScreen._textHeightBehavior,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: palette.title,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    CheckoutInputField(
                      label: 'checkout.full_name'.tr(),
                      controller: _nameController,
                      fillColor: fieldFill,
                    ),
                    const SizedBox(height: 12),
                    CheckoutPhoneField(
                      label: 'auth.phone_number'.tr(),
                      controller: _phoneController,
                      fillColor: fieldFill,
                    ),
                    const SizedBox(height: 12),
                    CheckoutInputField(
                      label: 'profile.contact_message'.tr(),
                      controller: _messageController,
                      hintText: 'profile.contact_message_hint'.tr(),
                      maxLines: 5,
                      fillColor: fieldFill,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: AppPrimaryButton(
                        label: 'profile.contact_send'.tr(),
                        enabled: !_isSubmitting,
                        onPressed: _submit,
                        fontSize: 17,
                        child: _isSubmitting
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.black
                                      : Colors.white,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
