import 'package:flutter/material.dart';

import '../../app/theme/app_palette.dart';

/// Shared success snack banner (registration, wishlist, etc.).
class AppSuccessBanner extends StatelessWidget {
  const AppSuccessBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onClose,
    this.isError = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback onClose;
  final bool isError;

  static const borderRadius = 26.0;
  static const iconSize = 30.0;
  static const checkIconSize = 16.0;
  static const titleFontSize = 18.0;
  static const subtitleFontSize = 16.0;
  static const horizontalPadding = 12.0;
  static const verticalPadding = 10.0;
  static const iconTextSpacing = 8.0;
  static const titleToSubtitleSpacing = 4.0;
  static const closeInset = 8.0;
  static const closeIconSize = 18.0;
  static const closeIconColor = Color(0xFF939393);
  static const titleLetterSpacing = titleFontSize * -0.02;
  static const subtitleLetterSpacing = subtitleFontSize * -0.02;

  static const _tightTextHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surface,
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              horizontalPadding,
              verticalPadding,
              horizontalPadding + closeIconSize + closeInset,
              verticalPadding,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: iconSize,
                  height: iconSize,
                  decoration: BoxDecoration(
                    color: isError
                        ? const Color(0xFFD73838)
                        : palette.title,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isError ? Icons.close_rounded : Icons.check_rounded,
                    size: checkIconSize,
                    color: palette.surface,
                  ),
                ),
                const SizedBox(width: iconTextSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textHeightBehavior: _tightTextHeightBehavior,
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.w600,
                          letterSpacing: titleLetterSpacing,
                          height: 1.0,
                          color: palette.title,
                        ),
                      ),
                      if (subtitle.trim().isNotEmpty) ...[
                        const SizedBox(height: titleToSubtitleSpacing),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: _tightTextHeightBehavior,
                          style: TextStyle(
                            fontSize: subtitleFontSize,
                            fontWeight: FontWeight.w400,
                            letterSpacing: subtitleLetterSpacing,
                            height: 1.0,
                            color: palette.subtitle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: closeInset,
            right: closeInset,
            child: GestureDetector(
              onTap: onClose,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.close,
                  size: closeIconSize,
                  color: closeIconColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
