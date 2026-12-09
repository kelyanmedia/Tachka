import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';

class CategoryDetailSearchBar extends StatelessWidget {
  const CategoryDetailSearchBar({
    super.key,
    required this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.onSortTap,
    this.onFilterTap,
    this.showSort = true,
    this.showFilter = true,
    this.searchIconAtStart = false,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onSortTap;
  final VoidCallback? onFilterTap;
  final bool showSort;
  final bool showFilter;
  final bool searchIconAtStart;

  static const barHeight = 36.0;
  static const actionButtonSize = barHeight;
  static const _actionButtonSize = actionButtonSize;
  static const _barHeight = barHeight;
  static const _searchIconSize = 16.0;
  static const _iconSize = 20.0;
  static const _darkIconColor = Color(0xFF595959);

  static const _noBorder = InputDecoration(
    filled: true,
    fillColor: Colors.transparent,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    disabledBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
  );

  ColorFilter? _darkModeIconFilter(BuildContext context) {
    if (Theme.of(context).brightness != Brightness.dark) {
      return null;
    }
    return const ColorFilter.mode(_darkIconColor, BlendMode.srcIn);
  }

  Widget _actionButton({
    required BuildContext context,
    required VoidCallback? onTap,
    required Widget icon,
  }) {
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: _actionButtonSize,
        height: _actionButtonSize,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: icon,
      ),
    );
  }

  Widget _searchIcon(AppPalette palette) {
    return SvgPicture.asset(
      ResIcons.search,
      width: _searchIconSize,
      height: _searchIconSize,
      colorFilter: ColorFilter.mode(
        palette.fieldHint,
        BlendMode.srcIn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final darkIconFilter = _darkModeIconFilter(context);

    return Row(
      children: [
        Expanded(
          child: Container(
            height: _barHeight,
            decoration: BoxDecoration(
              color: palette.fieldFill,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                if (searchIconAtStart) ...[
                  _searchIcon(palette),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    textAlignVertical: TextAlignVertical.center,
                    cursorColor: AppColors.brand100,
                    cursorHeight: 16,
                    keyboardType: TextInputType.text,
                    textCapitalization: TextCapitalization.none,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      height: 1.2,
                      color: palette.title,
                    ),
                    decoration: _noBorder.copyWith(
                      hintText: 'home.search'.tr(),
                      hintStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 1.2,
                        color: palette.fieldHint,
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (value) {
                      onSubmitted?.call(value);
                      FocusScope.of(context).unfocus();
                    },
                  ),
                ),
                if (!searchIconAtStart) ...[
                  const SizedBox(width: 8),
                  _searchIcon(palette),
                ],
              ],
            ),
          ),
        ),
        if (showSort) ...[
          const SizedBox(width: 8),
          _actionButton(
            context: context,
            onTap: onSortTap,
            icon: darkIconFilter == null
                ? Image.asset(
                    ResIcons.sort,
                    width: _iconSize,
                    height: _iconSize,
                    fit: BoxFit.contain,
                  )
                : ColorFiltered(
                    colorFilter: darkIconFilter,
                    child: Image.asset(
                      ResIcons.sort,
                      width: _iconSize,
                      height: _iconSize,
                      fit: BoxFit.contain,
                    ),
                  ),
          ),
        ],
        if (showFilter) ...[
          const SizedBox(width: 8),
          _actionButton(
            context: context,
            onTap: onFilterTap,
            icon: SvgPicture.asset(
              ResIcons.filter,
              width: _iconSize,
              height: _iconSize,
              colorFilter: ColorFilter.mode(
                Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : palette.fieldIcon,
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
