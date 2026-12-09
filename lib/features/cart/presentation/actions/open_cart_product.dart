import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_locale_code_provider.dart';
import '../../../home/presentation/models/home_models.dart';
import '../../../home/presentation/providers/home_products_provider.dart';
import '../../../home/presentation/widgets/product_detail_sheet.dart';
import '../../../products/data/products_api.dart';
import '../../../products/presentation/mappers/product_mapper.dart';
import '../../../products/presentation/providers/category_products_provider.dart';
import '../../data/models/remote_cart_item.dart';

Future<void> openCartProductDetail(WidgetRef ref, RemoteCartItem item) async {
  final product = await _productForCartItem(ref, item);
  await ProductDetailSheet.show(product);
}

Future<HomeProductItem> _productForCartItem(
  WidgetRef ref,
  RemoteCartItem item,
) async {
  final languageCode = ref.read(appLocaleCodeProvider);
  final knownSlug = item.slug.trim();
  if (knownSlug.isNotEmpty) {
    final fromFeed = _matchFeed(ref, item.productId, languageCode);
    if (fromFeed != null) return fromFeed;
    return _preview(item, routeId: knownSlug);
  }

  final fromFeed = _matchFeed(ref, item.productId, languageCode);
  if (fromFeed != null) return fromFeed;

  final name = item.name.trim();
  if (name.isNotEmpty && item.productId > 0) {
    try {
      final page = await ref.read(productsRepositoryProvider).fetchProducts(
            ProductsQuery(search: name, perPage: 10),
          );
      for (final product in page.products) {
        if (product.id == item.productId && product.slug.trim().isNotEmpty) {
          return mapAppProductToHomeItem(
            product,
            languageCode: languageCode,
          );
        }
      }
    } catch (_) {
      // The cart line still opens with the name, price, and image we have.
    }
  }

  final routeId = knownSlug.isNotEmpty
      ? knownSlug
      : (item.productId > 0 ? '${item.productId}' : item.name);
  return _preview(item, routeId: routeId);
}

HomeProductItem? _matchFeed(
  WidgetRef ref,
  int productId,
  String languageCode,
) {
  if (productId <= 0) return null;
  final feed = ref.read(homeFeedProvider).asData?.value;
  if (feed == null) return null;

  for (final product in [
    ...feed.bestsellers,
    ...feed.recommendations,
    ...feed.newArrivals,
  ]) {
    if (product.id == productId && product.routeId.isNotEmpty) {
      return mapAppProductToHomeItem(product, languageCode: languageCode);
    }
  }
  return null;
}

HomeProductItem _preview(RemoteCartItem item, {required String routeId}) {
  final volume = item.volume.trim();
  final image = item.imageUrl.trim();
  return HomeProductItem(
    id: routeId,
    productId: item.productId > 0 ? item.productId : null,
    title: item.name,
    subtitle: volume,
    price: item.unitPrice.amountValue,
    oldPrice: 0,
    imagePaths: image.isEmpty ? const [] : [image],
    volumeLabels: volume.isEmpty ? const [] : [volume],
    variantIds: item.productVariantId > 0 ? [item.productVariantId] : const [],
  );
}
