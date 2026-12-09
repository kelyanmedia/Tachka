import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/auth_input_styles.dart';
import '../theme/auth_theme.dart';

class AuthPasswordField extends StatefulWidget {
  const AuthPasswordField({
    super.key,
    required this.controller,
    this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _obscure = true;
  late final _ObscuringTextController _controller;
  bool _syncing = false;

  bool get _hasText => _controller.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller = _ObscuringTextController(value: widget.controller.value)
      ..obscure = _obscure;
    _controller.addListener(_pushToParent);
    widget.controller.addListener(_pullFromParent);
  }

  @override
  void didUpdateWidget(AuthPasswordField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_pullFromParent);
      widget.controller.addListener(_pullFromParent);
      _controller.value = widget.controller.value;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_pullFromParent);
    _controller
      ..removeListener(_pushToParent)
      ..dispose();
    super.dispose();
  }

  void _pushToParent() {
    if (_syncing) return;
    _syncing = true;
    widget.controller.value = _controller.value;
    _syncing = false;
    setState(() {});
  }

  void _pullFromParent() {
    if (_syncing || _controller.value == widget.controller.value) return;
    _syncing = true;
    _controller.value = widget.controller.value;
    _syncing = false;
    setState(() {});
  }

  void _toggleObscure() {
    setState(() {
      _obscure = !_obscure;
      _controller.obscure = _obscure;
    });
    _controller.rebuild();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      height: AuthInputStyles.fieldHeight,
      decoration: AuthInputStyles.fieldDecoration(context),
      padding: const EdgeInsets.symmetric(
        horizontal: AuthInputStyles.horizontalPadding,
      ),
      alignment: Alignment.center,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: widget.onChanged,
              // Do not use [TextField.obscureText] — Flutter briefly reveals
              // the last typed character on iOS/Android.
              obscureText: false,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              enableSuggestions: false,
              autocorrect: false,
              enableIMEPersonalizedLearning: false,
              smartDashesType: SmartDashesType.disabled,
              smartQuotesType: SmartQuotesType.disabled,
              spellCheckConfiguration: const SpellCheckConfiguration.disabled(),
              autofillHints: const [AutofillHints.password],
              inputFormatters: [
                LengthLimitingTextInputFormatter(64),
              ],
              style: _obscure && _hasText
                  ? AuthInputStyles.obscuredStyleFor(context)
                  : AuthInputStyles.valueStyleFor(context),
              scrollPadding: EdgeInsets.only(bottom: keyboardInset + 48),
              decoration: AuthInputStyles.inputDecoration(
                context,
                hintText: 'auth.password_hint'.tr(),
              ),
            ),
          ),
          GestureDetector(
            onTap: _toggleObscure,
            behavior: HitTestBehavior.opaque,
            child: Icon(
              _obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AuthTheme.iconColor(context),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _ObscuringTextController extends TextEditingController {
  _ObscuringTextController({
    required TextEditingValue value,
    this.obscuringCharacter = '●',
  }) : super.fromValue(value);

  final String obscuringCharacter;
  bool obscure = true;

  void rebuild() => notifyListeners();

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (!obscure || text.isEmpty) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }

    return TextSpan(
      style: style,
      text: obscuringCharacter * text.length,
    );
  }
}
