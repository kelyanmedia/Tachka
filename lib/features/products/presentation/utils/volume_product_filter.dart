import '../../data/models/app_product.dart';
import '../../data/models/products_page_result.dart';

/// Client-side volume match used when the catalog API facet is applied
/// locally (variants expose free-text volume labels).
bool productMatchesVolume(AppProduct product, String volume) {
  final target = volume.trim();
  if (target.isEmpty) return true;

  return product.variants.any((variant) {
    final digits = variant.volume.replaceAll(RegExp(r'[^0-9]'), '');
    return digits == target ||
        variant.volume == target ||
        variant.volume.contains(target);
  });
}

List<AppProduct> filterProductsByVolume(
  List<AppProduct> products,
  String? volume,
) {
  final target = volume?.trim() ?? '';
  if (target.isEmpty) return products;

  return products
      .where((product) => productMatchesVolume(product, target))
      .toList(growable: false);
}

List<AppProduct> filterProductsByPrice(
  List<AppProduct> products, {
  double? minPrice,
  double? maxPrice,
}) {
  if (minPrice == null && maxPrice == null) return products;

  return products.where((product) {
    final amount = product.price.amountValue;
    if (minPrice != null && amount < minPrice.round()) return false;
    if (maxPrice != null && amount > maxPrice.round()) return false;
    return true;
  }).toList(growable: false);
}

ProductsPageResult applyLocalCatalogFilters(
  ProductsPageResult result, {
  String? volume,
  double? minPrice,
  double? maxPrice,
}) {
  final products = filterProductsByPrice(
    filterProductsByVolume(result.products, volume),
    minPrice: minPrice,
    maxPrice: maxPrice,
  );
  if (identical(products, result.products)) return result;
  return ProductsPageResult(products: products, meta: result.meta);
}
