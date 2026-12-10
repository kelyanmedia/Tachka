import 'package:flutter/material.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../../../auth/presentation/widgets/auth_phone_field.dart';
import 'checkout_input_field.dart';

/// Phone field styled like [CheckoutInputField], with a country picker.
///
/// Works on top of a plain [TextEditingController] so existing forms keep
/// reading `controller.text`: it always holds the full international number
/// (`+998901234567`), or an empty string while no digits are entered.
class CheckoutPhoneField extends StatefulWidget {
  const CheckoutPhoneField({
    super.key,
    required this.controller,
    this.label,
    this.fillColor,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final String? label;
  final Color? fillColor;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;

  static const defaultCountry = IsoCode.UZ;

  /// Parses a stored phone (`+998…`, `998…` or a bare national number).
  static PhoneNumber parse(String raw) {
    final text = raw.trim();
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const PhoneNumber(isoCode: defaultCountry, nsn: '');
    }
    try {
      if (text.startsWith('+')) return PhoneNumber.parse(text);

      final national = PhoneNumber.parse(
        digits,
        destinationCountry: defaultCountry,
      );
      if (national.isValid()) return national;

      final international = PhoneNumber.parse('+$digits');
      if (international.isValid()) return international;

      return national;
    } catch (_) {
      return PhoneNumber(isoCode: defaultCountry, nsn: digits);
    }
  }

  /// International form for sending to the API, or '' if no number entered.
  static String format(PhoneNumber phone) =>
      phone.nsn.isEmpty ? '' : phone.international;

  static bool isValid(String raw) {
    final phone = parse(raw);
    return phone.nsn.isNotEmpty && phone.isValid();
  }

  @override
  State<CheckoutPhoneField> createState() => _CheckoutPhoneFieldState();
}

class _CheckoutPhoneFieldState extends State<CheckoutPhoneField> {
  late final PhoneController _phoneController;

  @override
  void initState() {
    super.initState();
    _phoneController = PhoneController(
      initialValue: CheckoutPhoneField.parse(widget.controller.text),
    );
    _phoneController.addListener(_onPhoneChanged);
    widget.controller.addListener(_onExternalTextChanged);
  }

  @override
  void didUpdateWidget(covariant CheckoutPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onExternalTextChanged);
      widget.controller.addListener(_onExternalTextChanged);
      _onExternalTextChanged();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onExternalTextChanged);
    _phoneController.removeListener(_onPhoneChanged);
    _phoneController.dispose();
    super.dispose();
  }

  /// Form code set `controller.text` (e.g. profile loaded) → update picker.
  void _onExternalTextChanged() {
    final current = CheckoutPhoneField.format(_phoneController.value);
    if (widget.controller.text == current) return;
    _phoneController.value = CheckoutPhoneField.parse(widget.controller.text);
  }

  /// User typed or picked a country → mirror into `controller.text`.
  void _onPhoneChanged() {
    final formatted = CheckoutPhoneField.format(_phoneController.value);
    if (_writeExternal(formatted)) {
      widget.onChanged?.call(formatted);
    }
  }

  bool _writeExternal(String value) {
    if (widget.controller.text == value) return false;
    widget.controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
            style: CheckoutInputField.labelStyle(context),
          ),
          const SizedBox(height: 8),
        ],
        AuthPhoneField(
          controller: _phoneController,
          height: CheckoutInputField.fieldHeight,
          decoration: CheckoutInputField.fieldDecoration(
            context,
            fillColor: widget.fillColor,
          ),
          textInputAction: widget.textInputAction,
        ),
      ],
    );
  }
}
