import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../core/widgets/app_filter_chip.dart';
import '../models/category_filter_state.dart';

/// Selected catalog filters, pinned under search.
///
/// Uses Material [InputChip] so each value can be removed in one tap.
class ActiveFilterChips extends StatelessWidget {
  const ActiveFilterChips({
    super.key,
    required this.filter,
    required this.onChanged,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 0),
  });

  final CategoryFilterState filter;
  final ValueChanged<CategoryFilterState> onChanged;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final tokens = _tokens(filter);

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: AlignmentDirectional.topStart,
      child: tokens.isEmpty
          ? const SizedBox(width: double.infinity)
          : SizedBox(
              width: double.infinity,
              child: Padding(
                padding: padding,
                child: Wrap(
                  alignment: WrapAlignment.start,
                  spacing: AppFilterChip.chipGap,
                  runSpacing: AppFilterChip.chipGap,
                  children: [
                    for (final token in tokens)
                      _RemovableFilterChip(
                        label: token.label,
                        onDeleted: () => onChanged(token.clear(filter)),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _FilterToken {
  const _FilterToken({required this.label, required this.clear});

  final String label;
  final CategoryFilterState Function(CategoryFilterState filter) clear;
}

List<_FilterToken> _tokens(CategoryFilterState filter) {
  final tokens = <_FilterToken>[];

  for (var i = 0; i < filter.categories.length; i++) {
    final value = filter.categories[i].trim();
    if (value.isEmpty) continue;
    final label = i == 0 ? _text(filter.categoryLabel, value) : value;
    tokens.add(
      _FilterToken(
        label: label,
        clear: (current) {
          final next = [...current.categories]..remove(value);
          return current.copyWith(
            categories: next,
            clearCategoryLabel: next.isEmpty,
          );
        },
      ),
    );
  }

  for (var i = 0; i < filter.brands.length; i++) {
    final value = filter.brands[i].trim();
    if (value.isEmpty) continue;
    final label = i == 0 ? _text(filter.brandLabel, value) : value;
    tokens.add(
      _FilterToken(
        label: label,
        clear: (current) {
          final next = [...current.brands]..remove(value);
          return current.copyWith(
            brands: next,
            clearBrandLabel: next.isEmpty,
          );
        },
      ),
    );
  }

  final application = filter.applicationValue?.trim() ?? '';
  if (application.isNotEmpty) {
    tokens.add(
      _FilterToken(
        label: _text(filter.applicationLabel, application),
        clear: (current) => current.copyWith(
          clearApplicationValue: true,
          clearApplicationLabel: true,
          attributes: [
            for (final attribute in current.attributes)
              if (attribute.trim() != application) attribute,
          ],
        ),
      ),
    );
  }

  final volume = filter.volumeValue?.trim() ?? '';
  if (volume.isNotEmpty) {
    tokens.add(
      _FilterToken(
        label: _text(filter.volumeLabel, volume),
        clear: (current) => current.copyWith(
          clearVolumeValue: true,
          clearVolumeLabel: true,
        ),
      ),
    );
  }

  for (final value in filter.availability) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) continue;
    tokens.add(
      _FilterToken(
        label: trimmed,
        clear: (current) => current.copyWith(
          availability: [
            for (final item in current.availability)
              if (item.trim() != trimmed) item,
          ],
        ),
      ),
    );
  }

  for (final value in filter.attributes) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == application) continue;
    tokens.add(
      _FilterToken(
        label: trimmed,
        clear: (current) => current.copyWith(
          attributes: [
            for (final item in current.attributes)
              if (item.trim() != trimmed) item,
          ],
        ),
      ),
    );
  }

  if (filter.minPrice != null || filter.maxPrice != null) {
    tokens.add(
      _FilterToken(
        label: _priceLabel(filter.minPrice, filter.maxPrice),
        clear: (current) => current.copyWith(
          clearMinPrice: true,
          clearMaxPrice: true,
        ),
      ),
    );
  }

  return tokens;
}

String _text(String? label, String fallback) {
  final trimmed = label?.trim() ?? '';
  return trimmed.isEmpty ? fallback : trimmed;
}

String _priceLabel(double? min, double? max) {
  final from = min == null ? null : _formatPrice(min);
  final to = max == null ? null : _formatPrice(max);
  if (from != null && to != null) return '$from – $to UZS';
  if (from != null) return '${'filter.price_from'.tr()} $from UZS';
  return '${'filter.price_to'.tr()} $to UZS';
}

String _formatPrice(double value) {
  final text = value.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    if (i > 0 && (text.length - i) % 3 == 0) {
      buffer.write(' ');
    }
    buffer.write(text[i]);
  }
  return buffer.toString();
}

class _RemovableFilterChip extends StatelessWidget {
  const _RemovableFilterChip({
    required this.label,
    required this.onDeleted,
  });

  final String label;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDark
        ? AppPalette.primaryButtonTextColor
        : AppColors.white;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? null : AppColors.brand100,
        gradient: isDark ? AppPalette.gradient600 : null,
        borderRadius: BorderRadius.circular(AppFilterChip.borderRadius),
      ),
      child: InputChip(
        label: Text(label),
        onDeleted: onDeleted,
        deleteIcon: Icon(Icons.close_rounded, size: 16, color: foreground),
        deleteIconColor: foreground,
        labelStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1,
          letterSpacing: 0,
          color: foreground,
        ),
        color: const WidgetStatePropertyAll(Colors.transparent),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        pressElevation: 0,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppFilterChip.borderRadius),
        ),
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        labelPadding: const EdgeInsets.only(left: 8, right: 2),
      ),
    );
  }
}
