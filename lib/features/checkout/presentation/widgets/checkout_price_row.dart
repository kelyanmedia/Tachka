import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';

class CheckoutPriceRow extends StatelessWidget {
  const CheckoutPriceRow({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  static TextStyle _captionStyle(
    BuildContext context, {
    required Color color,
  }) {
    return AppTextStyles.caption.copyWith(
      fontFamily: Theme.of(context).platform == TargetPlatform.iOS
          ? '.SF Pro Text'
          : null,
      fontWeight: FontWeight.w400,
      height: 1,
      letterSpacing: 0,
      color: color,
    );
  }

  static TextStyle _labelStyle(BuildContext context) {
    return _captionStyle(context, color: AppColors.grey500);
  }

  static TextStyle _valueStyle(BuildContext context) {

    return _captionStyle(
      context,
      color: context.palette.title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          maxLines: 1,
          textHeightBehavior: _textHeightBehavior,
          style: _labelStyle(context),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return CustomPaint(
                  size: Size(constraints.maxWidth, 14),
                  painter: _DottedLinePainter(
                    color: palette.divider,
                    width: constraints.maxWidth,
                  ),
                );
              },
            ),
          ),
        ),
        Text(
          value,
          maxLines: 1,
          textAlign: TextAlign.right,
          textHeightBehavior: _textHeightBehavior,
          style: _valueStyle(context),
        ),
      ],
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  const _DottedLinePainter({
    required this.color,
    required this.width,
  });

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (width <= 0) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;

    const dashWidth = 2.0;
    const minGap = 3.0;
    final count = ((width + minGap) / (dashWidth + minGap)).floor().clamp(1, 200);
    final gap = count <= 1 ? 0.0 : (width - count * dashWidth) / (count - 1);
    final y = size.height / 2;
    var x = 0.0;

    for (var i = 0; i < count; i++) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x + dashWidth, y),
        paint,
      );
      x += dashWidth + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DottedLinePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.width != width;
  }
}
