class CategoryFilterState {
  const CategoryFilterState({
    this.brands = const [],
    this.categories = const [],
    this.availability = const [],
    this.attributes = const [],
    this.volumeValue,
    this.applicationValue,
    this.brandLabel,
    this.categoryLabel,
    this.volumeLabel,
    this.applicationLabel,
    this.minPrice,
    this.maxPrice,
    this.sort,
  });

  final List<String> brands;
  final List<String> categories;
  final List<String> availability;
  final List<String> attributes;

  /// Selected volume facet value (slug), if any.
  final String? volumeValue;

  /// Selected application/purpose facet value (slug), if any.
  final String? applicationValue;

  final String? brandLabel;
  final String? categoryLabel;
  final String? volumeLabel;
  final String? applicationLabel;

  final double? minPrice;
  final double? maxPrice;
  final String? sort;

  static const fallbackMinPrice = 0.0;
  static const fallbackMaxPrice = 10000000.0;

  String? get brand => brands.isEmpty ? null : brands.first;

  bool get hasActiveFilters =>
      brands.isNotEmpty ||
      categories.isNotEmpty ||
      availability.isNotEmpty ||
      attributes.isNotEmpty ||
      (volumeValue != null && volumeValue!.isNotEmpty) ||
      (applicationValue != null && applicationValue!.isNotEmpty) ||
      minPrice != null ||
      maxPrice != null ||
      (sort != null && sort!.isNotEmpty);

  CategoryFilterState copyWith({
    List<String>? brands,
    List<String>? categories,
    List<String>? availability,
    List<String>? attributes,
    String? volumeValue,
    String? applicationValue,
    String? brandLabel,
    String? categoryLabel,
    String? volumeLabel,
    String? applicationLabel,
    double? minPrice,
    double? maxPrice,
    String? sort,
    bool clearVolumeValue = false,
    bool clearApplicationValue = false,
    bool clearBrandLabel = false,
    bool clearCategoryLabel = false,
    bool clearVolumeLabel = false,
    bool clearApplicationLabel = false,
    bool clearMinPrice = false,
    bool clearMaxPrice = false,
    bool clearSort = false,
  }) {
    return CategoryFilterState(
      brands: brands ?? this.brands,
      categories: categories ?? this.categories,
      availability: availability ?? this.availability,
      attributes: attributes ?? this.attributes,
      volumeValue:
          clearVolumeValue ? null : (volumeValue ?? this.volumeValue),
      applicationValue: clearApplicationValue
          ? null
          : (applicationValue ?? this.applicationValue),
      brandLabel: clearBrandLabel ? null : (brandLabel ?? this.brandLabel),
      categoryLabel: clearCategoryLabel
          ? null
          : (categoryLabel ?? this.categoryLabel),
      volumeLabel: clearVolumeLabel ? null : (volumeLabel ?? this.volumeLabel),
      applicationLabel: clearApplicationLabel
          ? null
          : (applicationLabel ?? this.applicationLabel),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      sort: clearSort ? null : (sort ?? this.sort),
    );
  }

  static const initial = CategoryFilterState();
}
