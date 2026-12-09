import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/app_back_arrow.dart';
import '../../../../core/widgets/page_loading_shimmer.dart';
import '../../../../core/widgets/common_effect_button.dart';

import '../../../brands/data/models/app_brand.dart';
import '../../../brands/presentation/brand_catalog.dart';
import '../../../brands/presentation/providers/brands_provider.dart';
import '../../../products/data/models/catalog_filters_result.dart';
import '../../../products/presentation/providers/catalog_filters_provider.dart';
import '../models/category_filter_state.dart';
import '../widgets/filter_dropdown_field.dart';
import '../../../../app/theme/app_bottom_sheet_theme.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_primary_button.dart';

class CategoryFilterScreen extends ConsumerStatefulWidget {
  const CategoryFilterScreen({
    super.key,
    this.initialFilter = CategoryFilterState.initial,
    this.categorySlug,
    this.searchQuery,
  });

  final CategoryFilterState initialFilter;
  final String? categorySlug;
  final String? searchQuery;

  static const headerBorderRadius = 24.0;
  static const accentColor = AppColors.brand100;
  static const horizontalPadding = 16.0;
  static const fieldRadius = 12.0;
  static const actionButtonHeight = 56.0;
  static const actionButtonRadius = 100.0;
  static const actionButtonsGap = 12.0;

  static const _textHeightBehavior = TextHeightBehavior(
    applyHeightToFirstAscent: false,
    applyHeightToLastDescent: false,
  );

  @override
  ConsumerState<CategoryFilterScreen> createState() =>
      _CategoryFilterScreenState();
}

class _CategoryFilterScreenState extends ConsumerState<CategoryFilterScreen> {
  late CategoryFilterState _filter;
  late final TextEditingController _minPriceController;
  late final TextEditingController _maxPriceController;

  /// Display labels for selected dropdown values.
  String? _brandLabel;
  String? _categoryLabel;
  String? _volumeLabel;
  String? _applicationLabel;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _brandLabel = widget.initialFilter.brandLabel;
    _categoryLabel = widget.initialFilter.categoryLabel;
    _volumeLabel = widget.initialFilter.volumeLabel;
    _applicationLabel = widget.initialFilter.applicationLabel;
    _minPriceController = TextEditingController(
      text: widget.initialFilter.minPrice == null
          ? ''
          : _formatPrice(widget.initialFilter.minPrice!),
    );
    _maxPriceController = TextEditingController(
      text: widget.initialFilter.maxPrice == null
          ? ''
          : _formatPrice(widget.initialFilter.maxPrice!),
    );
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  CatalogFiltersQuery get _baseQuery => CatalogFiltersQuery(
        q: widget.searchQuery,
        category: widget.categorySlug,
      );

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

  double? _parsePrice(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return double.tryParse(digits);
  }

  void _onMinPriceChanged(String value) {
    final parsed = _parsePrice(value);
    setState(() {
      _filter = parsed == null
          ? _filter.copyWith(clearMinPrice: true)
          : _filter.copyWith(minPrice: parsed);
    });
  }

  void _onMaxPriceChanged(String value) {
    final parsed = _parsePrice(value);
    setState(() {
      _filter = parsed == null
          ? _filter.copyWith(clearMaxPrice: true)
          : _filter.copyWith(maxPrice: parsed);
    });
  }

  Future<void> _pickOption({
    required String title,
    required List<CatalogFacetOption> options,
    required String? currentValue,
    required void Function(CatalogFacetOption option) onSelected,
  }) async {
    if (options.isEmpty) return;

    final selected = await showModalBottomSheet<CatalogFacetOption>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final sheetPalette = context.palette;
        return Material(
          color: AppBottomSheetTheme.backgroundColor(context),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppBottomSheetTheme.borderRadius),
            topRight: Radius.circular(AppBottomSheetTheme.borderRadius),
          ),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.55,
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: sheetPalette.title,
                      ),
                    ),
                  ),
                  ...options.map(
                    (option) => ListTile(
                      title: Text(
                        option.count > 0
                            ? '${option.label} (${option.count})'
                            : option.label,
                        style: TextStyle(color: sheetPalette.title),
                      ),
                      trailing: currentValue == option.value
                          ? const Icon(
                              Icons.check,
                              color: CategoryFilterScreen.accentColor,
                            )
                          : null,
                      onTap: () => Navigator.of(context).pop(option),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (selected != null) {
      onSelected(selected);
    }
  }

  void _reset() {
    setState(() {
      _filter = CategoryFilterState.initial;
      _brandLabel = null;
      _categoryLabel = null;
      _volumeLabel = null;
      _applicationLabel = null;
      _minPriceController.clear();
      _maxPriceController.clear();
    });
  }

  void _close([CategoryFilterState? result]) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(result);
      return;
    }
    if (context.canPop()) {
      context.pop(result);
    }
  }

  void _apply() {
    _close(
      _filter.copyWith(
        brandLabel: _brandLabel,
        categoryLabel: _categoryLabel,
        volumeLabel: _volumeLabel,
        applicationLabel: _applicationLabel,
      ),
    );
  }

  List<CatalogFacetOption> _brandOptions({
    required CatalogFacet? facet,
    required List<AppBrand> brands,
  }) {
    if (brands.isNotEmpty) {
      return brandsWithoutRazliv(brands)
          .map(
            (brand) => CatalogFacetOption(
              value: brand.routeId,
              label: brand.name.isNotEmpty ? brand.name : brand.routeId,
              count: 0,
              selected: false,
            ),
          )
          .where((option) => option.value.isNotEmpty)
          .toList(growable: false);
    }

    return facet?.options ?? const [];
  }

  CatalogFacet? _facetByKeys(CatalogFiltersResult result, List<String> keys) {
    for (final key in keys) {
      for (final facet in result.facets) {
        if (facet.key == key) return facet;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final filtersAsync = ref.watch(catalogFiltersProvider(_baseQuery));
    final brands = ref.watch(brandsProvider).maybeWhen(
          data: (value) => value,
          orElse: () => const <AppBrand>[],
        );

    return Scaffold(
      backgroundColor: context.scaffoldFill,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              CategoryFilterScreen.horizontalPadding,
              topPadding + 8,
              CategoryFilterScreen.horizontalPadding,
              10,
            ),
            child: Row(
              children: [
                AppBackButton(
                  onPressed: _close,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'filter.title'.tr(),
                    textAlign: TextAlign.start,
                    textHeightBehavior:
                        CategoryFilterScreen._textHeightBehavior,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0,
                      height: 1,
                      color: palette.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtersAsync.when(
              loading: () => const PageLoadingShimmer.form(itemCount: 6),
              error: (_, _) => Center(
                child: IconButton(
                  onPressed: () =>
                      ref.invalidate(catalogFiltersProvider(_baseQuery)),
                  icon: Icon(Icons.refresh_rounded, color: palette.title),
                ),
              ),
              data: (result) => _buildForm(context, result, brands),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              CategoryFilterScreen.horizontalPadding,
              16,
              CategoryFilterScreen.horizontalPadding,
              bottomPadding + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppPrimaryButton(
                  label: 'filter.apply'.tr(),
                  onPressed: _apply,
                  height: CategoryFilterScreen.actionButtonHeight,
                  radius: CategoryFilterScreen.actionButtonRadius,
                  fontSize: 18,
                  backgroundColor: CategoryFilterScreen.accentColor,
                ),
                const SizedBox(height: CategoryFilterScreen.actionButtonsGap),
                CommonEffectButton(
                  label: 'filter.reset'.tr(),
                  onPressed: _reset,
                  height: CategoryFilterScreen.actionButtonHeight,
                  radius: CategoryFilterScreen.actionButtonRadius,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    CatalogFiltersResult result,
    List<AppBrand> brands,
  ) {
    final brandFacet = _facetByKeys(result, const ['brand']);
    final brandOptions = _brandOptions(facet: brandFacet, brands: brands);
    final categoryFacet = _facetByKeys(result, const ['category', 'categories']);
    final categoryOptions = categoryFacet?.options ?? const <CatalogFacetOption>[];
    final applicationFacet = _facetByKeys(result, const [
      'purpose',
      'application',
      'applicability',
    ]);

    final priceMin = result.priceRange.minValue;
    final priceMax = result.priceRange.maxValue;
    final rangeMin =
        priceMin < priceMax ? priceMin : CategoryFilterState.fallbackMinPrice;
    final rangeMax =
        priceMax > priceMin ? priceMax : CategoryFilterState.fallbackMaxPrice;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(CategoryFilterScreen.horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FilterSection(
            label: 'filter.select_category'.tr(),
            child: FilterDropdownField(
              value: _categoryLabel,
              hint: 'filter.category_placeholder'.tr(),
              onTap: () => _pickOption(
                title: 'filter.select_category'.tr(),
                options: categoryOptions,
                currentValue: _filter.categories.isEmpty
                    ? null
                    : _filter.categories.first,
                onSelected: (option) {
                  setState(() {
                    _categoryLabel = option.label;
                    _filter = _filter.copyWith(
                      categories: [option.value],
                      categoryLabel: option.label,
                    );
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          _FilterSection(
            label: 'filter.select_brand'.tr(),
            child: FilterDropdownField(
              value: _brandLabel,
              hint: 'filter.brand_placeholder'.tr(),
              onTap: () => _pickOption(
                title: 'filter.select_brand'.tr(),
                options: brandOptions,
                currentValue: _filter.brand,
                onSelected: (option) {
                  setState(() {
                    _brandLabel = option.label;
                    _filter = _filter.copyWith(brands: [option.value]);
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          _FilterSection(
            label: 'filter.application'.tr(),
            child: FilterDropdownField(
              value: _applicationLabel,
              hint: 'filter.application_placeholder'.tr(),
              onTap: () => _pickOption(
                title: 'filter.application'.tr(),
                options: applicationFacet?.options ?? const [],
                currentValue: _filter.applicationValue,
                onSelected: (option) {
                  setState(() {
                    _applicationLabel = option.label;
                    _filter = _filter.copyWith(
                      applicationValue: option.value,
                      applicationLabel: option.label,
                      attributes: _mergedAttributes(
                        application: option.value,
                      ),
                    );
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _FilterSection(
                  label: 'filter.price_from_label'.tr(),
                  child: _FilterPriceField(
                    hint: '${_formatPrice(rangeMin)} UZS',
                    controller: _minPriceController,
                    onChanged: _onMinPriceChanged,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _FilterSection(
                  label: 'filter.price_to_label'.tr(),
                  child: _FilterPriceField(
                    hint: '${_formatPrice(rangeMax)} UZS',
                    controller: _maxPriceController,
                    onChanged: _onMaxPriceChanged,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<String> _mergedAttributes({String? application}) {
    return [
      if (application != null && application.isNotEmpty) application,
    ];
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textHeightBehavior: CategoryFilterScreen._textHeightBehavior,
          style: AppTextStyles.fieldLabelOn(context),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _FilterPriceField extends StatelessWidget {
  const _FilterPriceField({
    required this.hint,
    required this.controller,
    required this.onChanged,
  });

  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: palette.fieldFill,
        borderRadius: BorderRadius.circular(CategoryFilterScreen.fieldRadius),
      ),
      alignment: Alignment.centerLeft,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        cursorColor: palette.title,
        onChanged: onChanged,
        textAlign: TextAlign.start,
        textAlignVertical: TextAlignVertical.center,
        style: AppTextStyles.body1.copyWith(
          height: 1,
          color: palette.title,
        ),
        decoration: InputDecoration(
          isDense: true,
          isCollapsed: true,
          filled: true,
          fillColor: Colors.transparent,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          hintText: hint,
          hintStyle: AppTextStyles.body1.copyWith(
            height: 1,
            color: palette.fieldHint,
          ),
        ),
      ),
    );
  }
}
