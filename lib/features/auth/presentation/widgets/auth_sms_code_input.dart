import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_auth/smart_auth.dart';

import '../theme/auth_input_styles.dart';
import '../theme/auth_theme.dart';
import '../utils/auth_form_validators.dart';

class AuthSmsCodeInput extends StatefulWidget {
  const AuthSmsCodeInput({
    super.key,
    this.length = AuthFormValidators.smsCodeLength,
    this.onChanged,
    this.onCompleted,
  });

  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<AuthSmsCodeInput> createState() => _AuthSmsCodeInputState();
}

class _AuthSmsCodeInputState extends State<AuthSmsCodeInput> {
  static const _boxWidth = 62.0;
  static const _boxHeight = 88.0;
  static const _boxGap = 8.0;

  static const _sizeSlots = AuthFormValidators.smsCodeLength;
  static const _fontSize = 26.0;
  static const _lineHeight = 28.0;
  static const _letterSpacingPercent = -0.02;

  final _focusNode = FocusNode();
  final _controller = TextEditingController();
  String _code = '';
  bool _smsListenActive = false;
  int _smsListenFailures = 0;

  TextStyle _digitStyle(BuildContext context, double scale) {
    final fontSize = _fontSize * scale;
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      height: _lineHeight / _fontSize,
      letterSpacing: fontSize * _letterSpacingPercent,
      color: AuthTheme.fieldTextColor(context),
    );
  }

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
    _listenForSms();
  }

  @override
  void dispose() {
    _smsListenActive = false;
    if (!kIsWeb && Platform.isAndroid) {
      SmartAuth.instance.removeUserConsentApiListener();
    }
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Android: SMS User Consent fills the code when the message arrives.
  /// iOS uses [AutofillHints.oneTimeCode] on the hidden field.
  Future<void> _listenForSms() async {
    if (kIsWeb || !Platform.isAndroid || _smsListenActive) return;
    if (_code.length >= widget.length) return;

    _smsListenActive = true;
    final result = await SmartAuth.instance.getSmsWithUserConsentApi(
      matcher: '(?<!\\d)\\d{${widget.length}}(?!\\d)',
    );
    _smsListenActive = false;
    if (!mounted) return;

    final code = result.data?.code;
    if (code != null && code.length == widget.length) {
      _applyCode(code);
      return;
    }

    // Consent times out after ~5 minutes. Keep listening while this screen
    // is open. A user cancel should not immediately reopen the sheet.
    if (result.hasError &&
        _code.length < widget.length &&
        _smsListenFailures < 2) {
      _smsListenFailures++;
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      _listenForSms();
    }
  }

  void _applyCode(String value) {
    _onCodeChanged(value);
  }

  void _onCodeChanged(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    final trimmed = digits.length > widget.length
        ? digits.substring(0, widget.length)
        : digits;

    if (trimmed != _code) {
      setState(() => _code = trimmed);
      widget.onChanged?.call(trimmed);
      if (trimmed.length == widget.length) {
        widget.onCompleted?.call(trimmed);
      }
    }

    if (_controller.text != trimmed) {
      _controller.value = TextEditingValue(
        text: trimmed,
        selection: TextSelection.collapsed(offset: trimmed.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: 0,
            child: SizedBox(
              height: 1,
              width: 1,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                scrollPadding: const EdgeInsets.only(bottom: 120),
                autofillHints: const [AutofillHints.oneTimeCode],
                enableSuggestions: false,
                autocorrect: false,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                onChanged: _onCodeChanged,
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final designRow = _sizeSlots * _boxWidth +
                  (_sizeSlots - 1) * _boxGap;
              final maxWidth = constraints.maxWidth;
              final scale = maxWidth >= designRow || designRow == 0
                  ? 1.0
                  : maxWidth / designRow;
              final boxWidth = _boxWidth * scale;
              final boxHeight = _boxHeight * scale;
              final gap = _boxGap * scale;

              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.length, (index) {
                  final digit = index < _code.length ? _code[index] : '';
                  final isActive =
                      _focusNode.hasFocus && index == _code.length;

                  return Padding(
                    padding: EdgeInsets.only(
                      left: index == 0 ? 0 : gap,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: boxWidth,
                      height: boxHeight,
                      alignment: Alignment.center,
                      decoration: isActive
                          ? AuthInputStyles.fieldDecoration(context).copyWith(
                              border: Border.all(
                                color: AuthTheme.linkColor(context),
                                width: 1,
                              ),
                            )
                          : AuthInputStyles.fieldDecoration(context),
                      child: Text(
                        digit,
                        style: _digitStyle(context, scale),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }
}
