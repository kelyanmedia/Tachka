import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../theme/auth_input_styles.dart';
import 'auth_country_selector.dart';

/// Phone input with a country picker (all countries, bundled offline by
/// `phone_numbers_parser`) + dial code + national number.
class AuthPhoneField extends StatefulWidget {
  const AuthPhoneField({
    super.key,
    required this.controller,
    this.onChanged,
    this.height,
    this.decoration,
    this.textInputAction = TextInputAction.next,
  });

  final PhoneController controller;
  final ValueChanged<PhoneNumber>? onChanged;

  /// Defaults to [AuthInputStyles.fieldHeight].
  final double? height;

  /// Defaults to [AuthInputStyles.fieldDecoration].
  final BoxDecoration? decoration;

  final TextInputAction textInputAction;

  /// Shown at the top of the country picker, above the full list.
  static const favoriteCountries = <IsoCode>[
    IsoCode.UZ,
    IsoCode.RU,
    IsoCode.KZ,
    IsoCode.KG,
    IsoCode.TJ,
  ];

  @override
  State<AuthPhoneField> createState() => _AuthPhoneFieldState();
}

class _AuthPhoneFieldState extends State<AuthPhoneField> {
  final _focusNode = FocusNode();
  late final TextEditingController _textController;

  static const _countryNavigator = CountrySelectorNavigator.modalBottomSheet(
    favorites: AuthPhoneField.favoriteCountries,
  );

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.controller.value.formatNsn(),
    );
    widget.controller.addListener(_onPhoneControllerChanged);
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onPhoneControllerChanged);
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onPhoneControllerChanged() {
    final formatted = widget.controller.value.formatNsn();
    if (_textController.text != formatted) {
      final selection = _textController.selection;
      final nextOffset = selection.extentOffset == _textController.text.length ||
              selection.extentOffset >= formatted.length
          ? formatted.length
          : selection.extentOffset;
      _textController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: nextOffset),
      );
    }
    setState(() {});
  }

  /// Keep only digits for national number — users should not type +998 here.
  void _onNationalNumberChanged(String value) {
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    widget.controller.changeNationalNumber(digitsOnly);
    widget.onChanged?.call(widget.controller.value);
  }

  Future<void> _openCountrySelector() async {
    final selected = await _countryNavigator.show(context);
    if (selected == null || !mounted) return;

    widget.controller.changeCountry(selected);
    widget.onChanged?.call(widget.controller.value);
    _focusNode.requestFocus();
  }

  void _focusNumberField() {
    _focusNode.requestFocus();
  }

  String get _dialCode => '+${widget.controller.value.countryCode}';

  bool get _hasNationalNumber =>
      widget.controller.value.nsn.replaceAll(RegExp(r'[^0-9]'), '').isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final dialCodeStyle = _hasNationalNumber
        ? AuthInputStyles.valueStyleFor(context)
        : AuthInputStyles.hintStyleFor(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: widget.height ?? AuthInputStyles.fieldHeight,
      decoration: widget.decoration ?? AuthInputStyles.fieldDecoration(context),
      padding: const EdgeInsets.symmetric(
        horizontal: AuthInputStyles.horizontalPadding,
      ),
      alignment: Alignment.center,
      child: Row(
        children: [
          AuthCountrySelector(
            isoCode: widget.controller.value.isoCode,
            onTap: _openCountrySelector,
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _focusNumberField,
            behavior: HitTestBehavior.opaque,
            child: Text(
              _dialCode,
              style: dialCodeStyle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _textController,
              focusNode: _focusNode,
              keyboardType: TextInputType.number,
              textInputAction: widget.textInputAction,
              style: AuthInputStyles.valueStyleFor(context),
              scrollPadding: EdgeInsets.only(bottom: keyboardInset + 48),
              onChanged: _onNationalNumberChanged,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: AuthInputStyles.inputDecoration(
                context,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
