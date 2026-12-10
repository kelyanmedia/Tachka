import '../../../../core/utils/youtube.dart';
import '../../../../core/localization/localized_text.dart';

class HomePromoItem {
  const HomePromoItem({
    required this.imagePath,
    this.titleKey,
    this.subtitleKey,
    this.percentKey,
  });

  final String imagePath;
  final String? titleKey;
  final String? subtitleKey;
  final String? percentKey;
}

class HomeCategoryItem {
  const HomeCategoryItem({
    required this.id,
    required this.labelKey,
    required this.imagePath,
    this.isSvg = false,
    this.name,
    this.titleText,
    this.isNetworkImage = false,
  });

  final String id;
  final String labelKey;
  final String imagePath;
  final bool isSvg;
  final String? name;
  final LocalizedText? titleText;
  final bool isNetworkImage;
}

class ProductSpecItem {
  ProductSpecItem({
    this.labelKey = '',
    this.label,
    this.value,
    this.valueKey,
  }) : assert(
          (labelKey.isNotEmpty || (label != null && label.isNotEmpty)) &&
              (value != null || valueKey != null),
        );

  final String labelKey;
  final String? label;
  final String? value;
  final String? valueKey;

  String resolveLabel() {
    if (label != null && label!.isNotEmpty) {
      return label!;
    }
    return labelKey;
  }
}

class ProductReviewItem {
  const ProductReviewItem({
    required this.authorName,
    required this.rating,
    this.textKey = '',
    this.text,
    this.imagePaths = const [],
    this.verifiedPurchase = true,
    this.authorAvatarUrl,
  });

  final String authorName;
  final double rating;
  final String textKey;
  final String? text;
  final List<String> imagePaths;
  final bool verifiedPurchase;
  final String? authorAvatarUrl;

  String get displayText {
    final direct = text?.trim();
    if (direct != null && direct.isNotEmpty) {
      return direct;
    }

    return textKey;
  }

  bool get usesTranslationKey =>
      (text == null || text!.trim().isEmpty) && textKey.isNotEmpty;

  bool get isNetworkImage {
    if (imagePaths.isEmpty) {
      return false;
    }

    final path = imagePaths.first;
    return path.startsWith('http://') || path.startsWith('https://');
  }
}

class HomeProductItem {
  const HomeProductItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.oldPrice,
    required this.imagePaths,
    this.productId,
    this.variantIds = const [],
    this.volumes = const [],
    this.volumeLabels = const [],
    this.availableCount = 0,
    this.hasStockInfo = false,
    this.availabilityValue,
    this.availabilityLabel,
    this.silverPrice,
    this.goldPrice,
    this.purchasedCount = 0,
    this.article = '',
    this.brand = '',
    this.productTypeKey = '',
    this.releaseFormKey = '',
    this.howToApplyKey = '',
    this.howToApply = '',
    this.description,
    this.specificationItems,
    this.reviews = const [],
    this.reviewsCount = 0,
    this.rating = 0,
    this.usePlaceholderContent = false,
    this.videoUrl,
    this.videoThumbnailPath,
  });

  final String id;
  final int? productId;
  final List<int> variantIds;
  final String title;
  final String subtitle;
  final int price;
  final int oldPrice;
  final List<String> imagePaths;
  final List<int> volumes;
  final List<String> volumeLabels;
  final int availableCount;
  final bool hasStockInfo;
  final String? availabilityValue;
  final String? availabilityLabel;
  final int? silverPrice;
  final int? goldPrice;
  final int purchasedCount;
  final String article;
  final String brand;
  final String productTypeKey;
  final String releaseFormKey;
  final String howToApplyKey;
  final String howToApply;
  final String? description;
  final List<ProductSpecItem>? specificationItems;
  final List<ProductReviewItem> reviews;
  final int reviewsCount;
  final double rating;
  final bool usePlaceholderContent;
  final String? videoUrl;
  final String? videoThumbnailPath;

  bool get hasVideoReview {
    final url = videoUrl?.trim() ?? '';
    return url.isNotEmpty;
  }

  String get videoReviewUrl => videoUrl?.trim() ?? '';

  String get videoReviewThumbnail {
    final thumb = videoThumbnailPath?.trim() ?? '';
    if (thumb.isNotEmpty) return thumb;
    final youTubeId = YouTube.videoId(videoReviewUrl);
    if (youTubeId != null) return YouTube.thumbnailUrl(youTubeId);
    if (imagePaths.isNotEmpty) return imagePaths.first;
    return '';
  }

  List<ProductReviewItem> get displayReviews => reviews;

  List<ProductSpecItem> get specs {
    if (specificationItems != null) {
      return specificationItems!
          .where((spec) {
            final value = spec.value?.trim() ?? '';
            final valueKey = spec.valueKey?.trim() ?? '';
            return value.isNotEmpty || valueKey.isNotEmpty;
          })
          .toList(growable: false);
    }

    return [
      if (article.trim().isNotEmpty)
        ProductSpecItem(labelKey: 'product.article', value: article),
      if (brand.trim().isNotEmpty)
        ProductSpecItem(labelKey: 'product.brand', value: brand),
      if (productTypeKey.trim().isNotEmpty)
        ProductSpecItem(
          labelKey: 'product.product_type',
          valueKey: productTypeKey,
        ),
      if (releaseFormKey.trim().isNotEmpty)
        ProductSpecItem(
          labelKey: 'product.release_form',
          valueKey: releaseFormKey,
        ),
    ];
  }

  List<String> get displayVolumeLabels {
    if (volumeLabels.isNotEmpty) {
      return volumeLabels;
    }

    return volumes.map((volume) => '$volume').toList();
  }

  int? variantIdForIndex(int index) {
    if (index >= 0 && index < variantIds.length) {
      return variantIds[index];
    }
    return variantIds.isNotEmpty ? variantIds.first : null;
  }

  String get howToApplyContent {
    final dedicated = howToApply.trim();
    if (dedicated.isNotEmpty) return dedicated;
    final fromApi = description?.trim() ?? '';
    if (fromApi.isNotEmpty) return fromApi;
    return '';
  }

  bool get usesTranslatedHowToApply => false;

  bool get hasVolumeChoice =>
      displayVolumeLabels.where((label) => label.trim().isNotEmpty).length > 1;

  bool get isAvailableForSale {
    if (_isUnavailableStatus(availabilityValue, availabilityLabel)) {
      return false;
    }
    if (hasStockInfo) {
      return availableCount > 0;
    }
    final code = availabilityValue?.trim().toLowerCase() ?? '';
    if (code == 'in_stock' ||
        code == 'in-stock' ||
        code == 'available') {
      return true;
    }
    return availableCount > 0;
  }

  static bool _isUnavailableStatus(String? value, String? label) {
    final code = value?.trim().toLowerCase() ?? '';
    const unavailableCodes = {
      'out_of_stock',
      'out-of-stock',
      'outofstock',
      'unavailable',
      'not_available',
      'not-available',
      'sold_out',
      'sold-out',
      'oos',
    };
    if (unavailableCodes.contains(code)) return true;

    final text = label?.trim().toLowerCase() ?? '';
    if (text.isEmpty) return false;
    return text.contains('нет в наличии') ||
        text.contains('нет на складе') ||
        text.contains('out of stock') ||
        text.contains('not available') ||
        text.contains('mavjud emas') ||
        text.contains('sotuvda yo');
  }
}

class HomeBlogItem {
  const HomeBlogItem({
    required this.id,
    required this.titleKey,
    required this.excerptKey,
    required this.date,
    required this.imagePath,
  });

  final String id;
  final String titleKey;
  final String excerptKey;
  final String date;
  final String imagePath;
}
