import '../../../cart/data/models/money_amount.dart';

class CatalogFacetOption {
  const CatalogFacetOption({
    required this.value,
    required this.label,
    required this.count,
    required this.selected,
  });

  final String value;
  final String label;
  final int count;
  final bool selected;

  factory CatalogFacetOption.fromJson(Map<String, dynamic> json) {
    return CatalogFacetOption(
      value: json['value']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse('${json['count'] ?? ''}') ?? 0,
      selected: json['selected'] == true,
    );
  }
}

class CatalogFacet {
  const CatalogFacet({
    required this.key,
    required this.title,
    required this.type,
    required this.options,
  });

  final String key;
  final String title;
  final String type;
  final List<CatalogFacetOption> options;

  bool get isMulti => type.contains('multi');

  factory CatalogFacet.fromJson(Map<String, dynamic> json) {
    final optionsJson = json['options'];
    return CatalogFacet(
      key: json['key']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      type: json['type']?.toString() ?? 'checkbox_multi',
      options: optionsJson is List
          ? optionsJson
              .whereType<Map<String, dynamic>>()
              .map(CatalogFacetOption.fromJson)
              .where((option) => option.value.isNotEmpty)
              .toList(growable: false)
          : const [],
    );
  }
}

class CatalogPriceRange {
  const CatalogPriceRange({
    required this.min,
    required this.max,
  });

  final MoneyAmount min;
  final MoneyAmount max;

  double get minValue => min.amountValue.toDouble();
  double get maxValue => max.amountValue.toDouble();

  factory CatalogPriceRange.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const CatalogPriceRange(
        min: MoneyAmount(amount: '0', currency: 'UZS', formatted: '0'),
        max: MoneyAmount(amount: '10000000', currency: 'UZS', formatted: '0'),
      );
    }

    return CatalogPriceRange(
      min: MoneyAmount.fromJson(json['min'] as Map<String, dynamic>?),
      max: MoneyAmount.fromJson(json['max'] as Map<String, dynamic>?),
    );
  }
}

class CatalogFiltersResult {
  const CatalogFiltersResult({
    required this.facets,
    required this.priceRange,
  });

  final List<CatalogFacet> facets;
  final CatalogPriceRange priceRange;

  factory CatalogFiltersResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final facetsJson = data['facets'];

    return CatalogFiltersResult(
      facets: facetsJson is List
          ? facetsJson
              .whereType<Map<String, dynamic>>()
              .map(CatalogFacet.fromJson)
              .where((facet) => facet.key.isNotEmpty)
              .toList(growable: false)
          : const [],
      priceRange: CatalogPriceRange.fromJson(
        data['price_range'] as Map<String, dynamic>?,
      ),
    );
  }
}

class CatalogFiltersQuery {
  const CatalogFiltersQuery({
    this.q,
    this.category,
    this.categories = const [],
    this.brand,
    this.brands = const [],
    this.attributes = const [],
    this.availability = const [],
    this.priceMin,
    this.priceMax,
    this.sort,
    this.perPage,
  });

  final String? q;
  final String? category;
  final List<String> categories;
  final String? brand;
  final List<String> brands;
  final List<String> attributes;
  final List<String> availability;
  final int? priceMin;
  final int? priceMax;
  final String? sort;
  final int? perPage;

  Map<String, dynamic> toQueryParameters() {
    final params = <String, dynamic>{};

    final trimmedQ = q?.trim();
    if (trimmedQ != null && trimmedQ.isNotEmpty) {
      params['q'] = trimmedQ;
    }

    final trimmedCategory = category?.trim();
    if (trimmedCategory != null && trimmedCategory.isNotEmpty) {
      params['category'] = trimmedCategory;
    }

    if (categories.isNotEmpty) {
      params['categories'] = categories;
    }

    final trimmedBrand = brand?.trim();
    if (trimmedBrand != null && trimmedBrand.isNotEmpty) {
      params['brand'] = trimmedBrand;
    }

    if (brands.isNotEmpty) {
      params['brands'] = brands;
    }

    if (attributes.isNotEmpty) {
      params['attributes'] = attributes;
    }

    if (availability.isNotEmpty) {
      params['availability'] = availability;
    }

    if (priceMin != null || priceMax != null) {
      params['price_min'] = priceMin ?? 0;
      params['price_max'] = priceMax ?? 10000000;
    }

    final trimmedSort = sort?.trim();
    if (trimmedSort != null && trimmedSort.isNotEmpty) {
      params['sort'] = trimmedSort;
    }

    if (perPage != null && perPage! > 0) {
      params['per_page'] = perPage;
    }

    return params;
  }

  @override
  bool operator ==(Object other) {
    return other is CatalogFiltersQuery &&
        other.q == q &&
        other.category == category &&
        _listEquals(other.categories, categories) &&
        other.brand == brand &&
        _listEquals(other.brands, brands) &&
        _listEquals(other.attributes, attributes) &&
        _listEquals(other.availability, availability) &&
        other.priceMin == priceMin &&
        other.priceMax == priceMax &&
        other.sort == sort &&
        other.perPage == perPage;
  }

  @override
  int get hashCode => Object.hash(
        q,
        category,
        Object.hashAll(categories),
        brand,
        Object.hashAll(brands),
        Object.hashAll(attributes),
        Object.hashAll(availability),
        priceMin,
        priceMax,
        sort,
        perPage,
      );
}

bool _listEquals(List<String> a, List<String> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
