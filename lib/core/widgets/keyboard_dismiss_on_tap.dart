import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Dismisses the keyboard when the user taps outside the focused text field.
class KeyboardDismissOnTap extends StatelessWidget {
  const KeyboardDismissOnTap({super.key, required this.child});

  final Widget child;

  static void dismiss() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus != null && focus.hasFocus) {
      focus.unfocus();
    }
    SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  }

  static bool _tapInsideFocusedField(Offset globalPosition) {
    final focus = FocusManager.instance.primaryFocus;
    final focusContext = focus?.context;
    if (focusContext == null) return false;

    final renderObject = focusContext.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return false;
    }

    final rect = renderObject.localToGlobal(Offset.zero) & renderObject.size;
    return rect.contains(globalPosition);
  }

  void _onPointerDown(PointerDownEvent event) {
    if (!_tapInsideFocusedField(event.position)) {
      dismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onPointerDown,
      child: child,
    );
  }
}
