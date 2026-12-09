import '../../../home/presentation/models/home_models.dart';
import '../../data/models/app_product.dart';
import '../../data/models/app_product_review.dart';
import '../../data/models/product_video.dart';

ProductReviewItem mapAppProductReviewToItem(AppProductReview review) {
  return ProductReviewItem(
    authorName: review.authorName,
    rating: review.rating,
    text: review.text,
    imagePaths: review.imageUrls,
    verifiedPurchase: review.verifiedPurchase,
    authorAvatarUrl: review.authorAvatarUrl,
  );
}

HomeProductItem mapAppProductToHomeItem(
  AppProduct product, {
  String? languageCode,
  List<ProductVideo>? videosOverride,
}) {
  final volumes = <int>[];
  final volumeLabels = <String>[];
  final variantIds = <int>[];

  for (final variant in product.variants) {
    if (variant.id <= 0) {
      continue;
    }

    final label = variant.volume.trim();
    if (label.isNotEmpty) {
      final existingIndex = volumeLabels.indexOf(label);
      if (existingIndex >= 0) {
        if (existingIndex < variantIds.length) {
          variantIds[existingIndex] = variant.id;
        }
        continue;
      }
    }

    volumeLabels.add(label);
    variantIds.add(variant.id);

    final parsed = int.tryParse(
      label.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    if (parsed != null && parsed > 0 && !volumes.contains(parsed)) {
      volumes.add(parsed);
    }
  }

  final variantStock = product.variants.fold<int>(
    0,
    (sum, variant) => sum + variant.stock,
  );
  final hasStockInfo = product.variants.isNotEmpty || product.stock != null;
  final availableCount = product.variants.isNotEmpty
      ? variantStock
      : (product.stock ?? 0);

  final availabilityLabel = product.availability.label.trim();
  final showAvailability = availabilityLabel.isNotEmpty &&
      !RegExp(r'^[a-z0-9_]+$').hasMatch(availabilityLabel);
  final specificationItems = <ProductSpecItem>[
    if (product.brand.name.trim().isNotEmpty)
      ProductSpecItem(labelKey: 'product.brand', value: product.brand.name),
    if (showAvailability)
      ProductSpecItem(
        labelKey: 'product.availability',
        value: availabilityLabel,
      ),
    ...product.specifications
        .where((spec) => spec.name.trim().isNotEmpty && spec.value.trim().isNotEmpty)
        .map(
          (spec) => ProductSpecItem(
            label: spec.name,
            value: spec.value,
          ),
        ),
  ];

  final description = product.description.trim().isNotEmpty
      ? product.description
      : product.shortDescription.trim();

  final videos = (videosOverride != null && videosOverride.isNotEmpty)
      ? videosOverride
      : product.videos;
  final primaryVideo = videos.isNotEmpty ? videos.first : null;
  final thumbnail = primaryVideo?.thumbnailUrl.trim().isNotEmpty == true
      ? primaryVideo!.thumbnailUrl
      : (product.imageUrls.isNotEmpty ? product.imageUrls.first : null);

  return HomeProductItem(
    id: product.routeId,
    productId: product.id,
    title: product.name.resolve(languageCode: languageCode),
    subtitle: product.subtitle,
    price: product.price.amountValue,
    oldPrice: product.oldPrice.amountValue,
    imagePaths: product.imageUrls,
    volumes: volumes,
    volumeLabels: volumeLabels,
    variantIds: variantIds,
    availableCount: availableCount,
    hasStockInfo: hasStockInfo,
    availabilityValue: product.availability.value,
    availabilityLabel: product.availability.label,
    silverPrice: product.silverPrice,
    goldPrice: product.goldPrice,
    purchasedCount: product.purchasedCount,
    article: product.routeId,
    brand: product.brand.name,
    description: description.isNotEmpty ? description : null,
    howToApply: product.howToApply,
    specificationItems: specificationItems,
    reviewsCount: product.reviewsCount,
    rating: product.rating,
    usePlaceholderContent: false,
    reviews: const [],
    videoUrl: primaryVideo?.url,
    videoThumbnailPath: thumbnail,
  );
}
