import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_assets.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/app_filter_chip.dart';
import 'category_detail_search_bar.dart';
import 'category_name_chip.dart';

/// Figma category detail header: expanded (02) → collapsed (03) on scroll.
///
/// [collapseT] `0` = search + back under it + title + 3 equal sort chips;
/// `1` = back + search + filter, title + sort dropdown (category) or chips.
class CategoryDetailCollapsingHeader extends StatelessWidget {
  const CategoryDetailCollapsingHeader({
    super.key,
    required this.collapseT,
    required this.topPadding,
    required this.title,
    required this.searchController,
    required this.searchFocusNode,
    required this.onSearchChanged,
    required this.onBack,
    required this.onFilterTap,
    this.chips = const [],
    this.collapsedTitle,
    this.collapsedChips,
    this.collapsedSortLabel,
    this.onCollapsedSortTap,
  });

  /// 0 = expanded (Figma 02), 1 = collapsed (Figma 03).
  final double collapseT;
  final double topPadding;
  final String title;

  /// Shown above the sticky chips while collapsed (e.g. product count).
  final String? collapsedTitle;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onBack;
  final VoidCallback onFilterTap;
  final List<CategoryDetailHeaderChip> chips;

  /// Horizontal chips while collapsed. Defaults to [chips].
  final List<CategoryDetailHeaderChip>? collapsedChips;

  /// When set with [onCollapsedSortTap], collapsed chips become a sort dropdown.
  final String? collapsedSortLabel;
  final VoidCallback? onCollapsedSortTap;

  static const _horizontalPadding = 16.0;
  static const _rowGap = 12.0;
  static const _stickyGap = 8.0;
  static const _titleFontSize = 22.0;
  static const _collapseRange = 88.0;

  /// Maps scroll offset → collapse progress.
  static double progressForOffset(double offset) {
    return (offset / _collapseRange).clamp(0.0, 1.0);
  }

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final t = collapseT.clamp(0.0, 1.0);
    final expandT = 1.0 - t;
    final searchBarHeight = AppBackMetrics.tapTargetSize;
    final stickyChips = collapsedChips ?? chips;
    final countTitle = collapsedTitle?.trim();
    final hasCountTitle = countTitle != null && countTitle.isNotEmpty;
    final useSortDropdown =
        collapsedSortLabel != null && onCollapsedSortTap != null;

    final topBackOpacity = Curves.easeIn.transform(t);
    final titleBackOpacity = Curves.easeOut.transform(expandT);

    final titleText = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.start,
      textHeightBehavior: _textHeightBehavior,
      style: TextStyle(
        fontSize: _titleFontSize,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.15,
        color: palette.title,
      ),
    );

    Widget? countLabel() {
      final text = collapsedTitle?.trim() ?? '';
      if (text.isEmpty) return null;
      return Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textHeightBehavior: _textHeightBehavior,
        style: AppTextStyles.caption.copyWith(
          height: 1.2,
          color: palette.muted,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        _horizontalPadding,
        topPadding + 8,
        _horizontalPadding,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: searchBarHeight,
            child: Row(
              children: [
                _WidthFade(
                  factor: t,
                  opacity: topBackOpacity,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: searchBarHeight,
                        child: Center(child: AppBackButton(onPressed: onBack)),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
                Expanded(
                  child: CategoryDetailSearchBar(
                    controller: searchController,
                    focusNode: searchFocusNode,
                    onChanged: onSearchChanged,
                    showSort: false,
                    showFilter: false,
                    searchIconAtStart: true,
                  ),
                ),
                const SizedBox(width: 8),
                _FilterActionButton(onTap: onFilterTap),
              ],
            ),
          ),
          if (useSortDropdown) ...[
            Padding(
              padding: const EdgeInsets.only(top: _rowGap),
              child: Row(
                children: [
                  _WidthFade(
                    factor: expandT,
                    opacity: titleBackOpacity,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppBackButton(onPressed: onBack),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                  Expanded(child: titleText),
                ],
              ),
            ),
            if (chips.isNotEmpty || collapsedSortLabel != null)
              Padding(
                padding: const EdgeInsets.only(top: _rowGap),
                child: _CrossfadeSlot(
                  t: t,
                  from: _EqualChipRow(chips: chips),
                  to: _CollapsedSortChip(
                    label: collapsedSortLabel!,
                    onTap: onCollapsedSortTap!,
                  ),
                ),
              ),
          ] else
            _CrossfadeSlot(
              t: t,
              from: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: _rowGap),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Opacity(
                          opacity: titleBackOpacity,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppBackButton(onPressed: onBack),
                              const SizedBox(width: 8),
                            ],
                          ),
                        ),
                        Expanded(child: titleText),
                      ],
                    ),
                  ),
                  if (hasCountTitle)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: countLabel() ?? const SizedBox.shrink(),
                    ),
                  if (chips.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: _rowGap),
                      child: _EqualChipRow(chips: chips),
                    ),
                ],
              ),
              to: Padding(
                padding: const EdgeInsets.only(top: _rowGap),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasCountTitle)
                      countLabel() ?? const SizedBox.shrink(),
                    if (hasCountTitle && stickyChips.isNotEmpty)
                      const SizedBox(height: _stickyGap),
                    if (stickyChips.isNotEmpty)
                      _FlatChipRow(chips: stickyChips),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CategoryDetailHeaderChip {
  const CategoryDetailHeaderChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
}

class _EqualChipRow extends StatelessWidget {
  const _EqualChipRow({required this.chips});

  final List<CategoryDetailHeaderChip> chips;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < chips.length; i++) ...[
          if (i > 0) const SizedBox(width: AppFilterChip.chipGap),
          Expanded(
            child: AppFilterChip(
              label: chips[i].label,
              isSelected: chips[i].isSelected,
              onTap: chips[i].onTap,
              expand: true,
            ),
          ),
        ],
      ],
    );
  }
}

class _CollapsedSortChip extends StatelessWidget {
  const _CollapsedSortChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: AppFilterChip.height,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(AppFilterChip.borderRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textHeightBehavior: _textHeightBehavior,
              style: AppTextStyles.body2.copyWith(
                height: 1,
                color: palette.title,
              ),
            ),
            const SizedBox(width: 8),
            Image.asset(
              ResIcons.downArrow,
              width: 12,
              height: 12,
              color: isDark ? AppColors.white : palette.title,
            ),
          ],
        ),
      ),
    );
  }
}

/// Outlined chips like Uzum «Narx, baho»: hug width, grey border, no fill.
class _FlatChipRow extends StatelessWidget {
  const _FlatChipRow({required this.chips});

  final List<CategoryDetailHeaderChip> chips;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: CategoryNameChip.height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: chips.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: CategoryNameChip.chipGap),
        itemBuilder: (context, index) {
          final chip = chips[index];
          return _FlatFilterChip(
            label: chip.label,
            isSelected: chip.isSelected,
            onTap: chip.onTap,
          );
        },
      ),
    );
  }
}

class _FlatFilterChip extends StatelessWidget {
  const _FlatFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: CategoryNameChip.height,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(CategoryNameChip.borderRadius),
          border: Border.all(color: AppColors.grey200, width: 1),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textHeightBehavior: const TextHeightBehavior(
            applyHeightToFirstAscent: false,
            applyHeightToLastDescent: false,
          ),
          style: AppTextStyles.body2.copyWith(
            height: 1,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
            color: isSelected
                ? palette.title
                : (Theme.of(context).brightness == Brightness.dark
                    ? AppColors.grey200
                    : AppColors.grey600),
          ),
        ),
      ),
    );
  }
}

/// Same-slot crossfade so the incoming widget does not stack under/over the old one.
class _CrossfadeSlot extends StatelessWidget {
  const _CrossfadeSlot({
    required this.t,
    required this.from,
    required this.to,
  });

  final double t;
  final Widget from;
  final Widget to;

  @override
  Widget build(BuildContext context) {
    final progress = t.clamp(0.0, 1.0);
    if (progress <= 0.001) return from;
    if (progress >= 0.999) return to;

    final fromOpacity = Curves.easeOutCubic.transform(1.0 - progress);
    final toOpacity = Curves.easeInCubic.transform(progress);
    final slide = 10.0 * progress;
    final incomingSlide = 10.0 * (1.0 - progress);

    return ClipRect(
      child: Stack(
        alignment: Alignment.topLeft,
        children: [
        IgnorePointer(
          ignoring: progress > 0.45,
          child: Opacity(
            opacity: fromOpacity,
            child: Transform.translate(
              offset: Offset(0, -slide),
              child: from,
            ),
          ),
        ),
        IgnorePointer(
          ignoring: progress < 0.55,
          child: Opacity(
            opacity: toOpacity,
            child: Transform.translate(
              offset: Offset(0, incomingSlide),
              child: to,
            ),
          ),
        ),
        ],
      ),
    );
  }
}

class _WidthFade extends StatelessWidget {
  const _WidthFade({
    required this.factor,
    required this.opacity,
    required this.child,
  });

  final double factor;
  final double opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (factor <= 0.001) {
      return const SizedBox.shrink();
    }

    return ClipRect(
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: factor.clamp(0.0, 1.0),
        child: Opacity(opacity: opacity.clamp(0.0, 1.0), child: child),
      ),
    );
  }
}

class _FilterActionButton extends StatelessWidget {
  const _FilterActionButton({required this.onTap});

  final VoidCallback onTap;

  static const _size = CategoryDetailSearchBar.barHeight;
  static const _iconSize = 20.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: SvgPicture.asset(
          ResIcons.filter,
          width: _iconSize,
          height: _iconSize,
          colorFilter: ColorFilter.mode(
            isDark ? Colors.white : palette.fieldIcon,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
