import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme/app_palette.dart';

/// "Размещая заказ, вы соглашаетесь…" with links to the site's
/// terms of use and public offer (Uzum-style checkout footer).
class CheckoutLegalNotice extends StatefulWidget {
  const CheckoutLegalNotice({super.key});

  static const termsUrl = 'https://carpro.uz/terms';
  static const offerUrl = 'https://carpro.uz/offer';

  @override
  State<CheckoutLegalNotice> createState() => _CheckoutLegalNoticeState();
}

class _CheckoutLegalNoticeState extends State<CheckoutLegalNotice> {
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () => _open(CheckoutLegalNotice.termsUrl);
  late final TapGestureRecognizer _offerTap = TapGestureRecognizer()
    ..onTap = () => _open(CheckoutLegalNotice.offerUrl);

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _offerTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.palette.subtitle;
    final linkStyle = TextStyle(
      decoration: TextDecoration.underline,
      decorationColor: color,
    );

    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          height: 1.4,
          color: color,
        ),
        children: [
          TextSpan(text: 'checkout.legal_prefix'.tr()),
          TextSpan(
            text: 'checkout.legal_terms'.tr(),
            style: linkStyle,
            recognizer: _termsTap,
          ),
          TextSpan(text: 'checkout.legal_middle'.tr()),
          TextSpan(
            text: 'checkout.legal_offer'.tr(),
            style: linkStyle,
            recognizer: _offerTap,
          ),
          TextSpan(text: 'checkout.legal_suffix'.tr()),
        ],
      ),
    );
  }
}
