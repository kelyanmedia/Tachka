import 'package:flutter/material.dart';

/// Auth layout with a fixed background (use
/// [Scaffold.resizeToAvoidBottomInset] = `false`).
///
/// - Header + text fields scroll together as one page
/// - Bottom button/footer stays pinned to the screen bottom
///   (keyboard overlays it instead of lifting it)
class AuthKeyboardSafeBody extends StatelessWidget {
  const AuthKeyboardSafeBody({
    super.key,
    required this.header,
    required this.form,
    required this.footer,
    this.horizontalPadding = 16,
    this.bottomExtra = 30,
  });

  final Widget header;
  final Widget form;
  final Widget footer;
  final double horizontalPadding;
  final double bottomExtra;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(bottom: 24 + keyboardInset),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    form,
                  ],
                ),
              ),
            ),
            footer,
            SizedBox(height: bottomPadding + bottomExtra),
          ],
        ),
      ),
    );
  }
}
