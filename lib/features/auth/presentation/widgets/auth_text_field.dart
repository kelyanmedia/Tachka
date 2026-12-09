import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/auth_input_styles.dart';

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      height: AuthInputStyles.fieldHeight,
      decoration: AuthInputStyles.fieldDecoration(context),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: textInputAction,
        keyboardType: keyboardType,
        autocorrect: keyboardType != TextInputType.emailAddress,
        inputFormatters: inputFormatters,
        style: AuthInputStyles.valueStyleFor(context),
        scrollPadding: EdgeInsets.only(bottom: keyboardInset + 48),
        decoration: AuthInputStyles.inputDecoration(
          context,
          hintText: hintText,
        ),
      ),
    );
  }
}
