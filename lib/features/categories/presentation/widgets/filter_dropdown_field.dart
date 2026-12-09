import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';

class FilterDropdownField extends StatelessWidget {
  const FilterDropdownField({
    super.key,
    required this.value,
    required this.hint,
    required this.onTap,
  });

  final String? value;
  final String hint;
  final VoidCallback onTap;

  static const fieldFontSize = 16.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasValue = value != null && value!.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: palette.fieldFill,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                hasValue ? value! : hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: _textHeightBehavior,
                style: TextStyle(
                  fontSize: fieldFontSize,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0,
                  height: 1,
                  color: hasValue ? palette.title : palette.fieldHint,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 22,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.white
                  : palette.fieldHint,
            ),
          ],
        ),
      ),
    );
  }
}
