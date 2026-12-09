import '../../../../core/json/json_parsers.dart';
import 'app_product.dart';

class ProductsPageMeta {
  const ProductsPageMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.hasNextPage,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool? hasNextPage;

  bool get hasMore {
    if (hasNextPage != null) return hasNextPage!;
    if (currentPage < lastPage) return true;
    if (total > 0 && perPage > 0) {
      return currentPage * perPage < total;
    }
    return false;
  }

  factory ProductsPageMeta.fromJson(Object? raw, {int itemCount = 0}) {
    final json = JsonParsers.asMap(raw);
    if (json == null) {
      return ProductsPageMeta(
        currentPage: 1,
        lastPage: 1,
        perPage: itemCount,
        total: itemCount,
        hasNextPage: false,
      );
    }

    return ProductsPageMeta.fromResponse(
      {'meta': json},
      itemCount: itemCount,
    );
  }

  factory ProductsPageMeta.fromResponse(
    Map<String, dynamic> json, {
    int itemCount = 0,
  }) {
    final meta = JsonParsers.asMap(json['meta']) ??
        JsonParsers.asMap(json['pagination']) ??
        const <String, dynamic>{};
    final source = meta.isNotEmpty ? meta : json;

    final currentPage = JsonParsers.asInt(
      source['current_page'] ?? source['currentPage'] ?? source['page'],
      fallback: 1,
    );
    var perPage = JsonParsers.asInt(
      source['per_page'] ?? source['perPage'] ?? source['limit'],
    );
    var total = JsonParsers.asInt(source['total']);
    var lastPage = JsonParsers.asInt(
      source['last_page'] ?? source['lastPage'] ?? source['pages'],
    );

    final links = JsonParsers.asMap(json['links']) ??
        JsonParsers.asMap(source['links']);
    final nextLink = JsonParsers.asString(
      links?['next'] ?? source['next_page_url'],
    );
    final hasNextLink =
        nextLink.isNotEmpty && nextLink.toLowerCase() != 'null';

    if (perPage <= 0) {
      perPage = itemCount;
    }
    if (lastPage <= 0 && total > 0 && perPage > 0) {
      lastPage = (total / perPage).ceil();
    }
    if (lastPage <= 0) {
      lastPage = 1;
    }

    final hasMore = hasNextLink ||
        currentPage < lastPage ||
        (total > 0 && perPage > 0 && currentPage * perPage < total) ||
        (total <= 0 && lastPage <= 1 && perPage > 0 && itemCount >= perPage);

    return ProductsPageMeta(
      currentPage: currentPage < 1 ? 1 : currentPage,
      lastPage: lastPage,
      perPage: perPage,
      total: total,
      hasNextPage: hasMore,
    );
  }
}

class ProductsPageResult {
  const ProductsPageResult({
    required this.products,
    required this.meta,
  });

  final List<AppProduct> products;
  final ProductsPageMeta meta;

  factory ProductsPageResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final products = data is List
        ? data
            .whereType<Map>()
            .map((item) => AppProduct.fromJson(
                  JsonParsers.asMap(item) ?? const <String, dynamic>{},
                ))
            .toList()
        : const <AppProduct>[];

    return ProductsPageResult(
      products: products,
      meta: ProductsPageMeta.fromResponse(json, itemCount: products.length),
    );
  }

  /// If the API ignores `page` / `per_page` and dumps every product,
  /// slice the payload so the UI can load more incrementally.
  ProductsPageResult ensurePaged({
    required int page,
    int perPage = ProductsQueryPageSize.value,
  }) {
    final safePage = page < 1 ? 1 : page;
    final safePerPage = perPage < 1 ? ProductsQueryPageSize.value : perPage;

    if (products.length <= safePerPage) {
      final inferredHasMore = meta.hasMore ||
          (products.length == safePerPage &&
              (meta.total == 0 || meta.total > products.length));
      if (inferredHasMore == meta.hasMore && meta.perPage > 0) {
        return this;
      }

      return ProductsPageResult(
        products: products,
        meta: ProductsPageMeta(
          currentPage: safePage,
          lastPage: inferredHasMore
              ? (meta.lastPage > safePage ? meta.lastPage : safePage + 1)
              : safePage,
          perPage: safePerPage,
          total: meta.total,
          hasNextPage: inferredHasMore,
        ),
      );
    }

    final total = meta.total;
    final pageCount = total > 0 ? total : products.length;
    final lastPage = (pageCount / safePerPage).ceil().clamp(1, 1 << 20);
    final start = ((safePage - 1) * safePerPage).clamp(0, products.length);
    final end = (start + safePerPage).clamp(start, products.length);

    return ProductsPageResult(
      products: products.sublist(start, end),
      meta: ProductsPageMeta(
        currentPage: safePage,
        lastPage: lastPage,
        perPage: safePerPage,
        total: meta.total,
      ),
    );
  }
}

abstract final class ProductsQueryPageSize {
  static const value = 20;
}
