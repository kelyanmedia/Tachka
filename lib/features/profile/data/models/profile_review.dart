import '../../../../core/config/app_config.dart';
import '../../../../core/localization/localized_text.dart';
import '../../presentation/models/user_review.dart';

class ProfileReviewProduct {
  const ProfileReviewProduct({
    required this.id,
    required this.slug,
    required this.name,
    required this.image,
  });

  final String id;
  final String slug;
  final String name;
  final String image;

  String get imageUrl => _resolveUrl(image);

  factory ProfileReviewProduct.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ProfileReviewProduct(
        id: '',
        slug: '',
        name: '',
        image: '',
      );
    }

    return ProfileReviewProduct(
      id: '${json['id'] ?? ''}'.trim(),
      slug: (json['slug'] ?? '').toString().trim(),
      name: LocalizedText.fromDynamic(json['name']).resolve(),
      image: (json['image'] ?? '').toString().trim(),
    );
  }

  static String _resolveUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return trimmed;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final origin = Uri.parse(AppConfig.apiBaseUrl).origin;
    return trimmed.startsWith('/') ? '$origin$trimmed' : '$origin/$trimmed';
  }
}

class ProfileReviewStatus {
  const ProfileReviewStatus({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  factory ProfileReviewStatus.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ProfileReviewStatus(value: '', label: '');
    }

    return ProfileReviewStatus(
      value: (json['value'] ?? '').toString().trim(),
      label: (json['label'] ?? '').toString().trim(),
    );
  }
}

class ProfileReview {
  const ProfileReview({
    required this.id,
    required this.product,
    required this.rating,
    required this.body,
    required this.status,
    this.orderNumber,
    this.isVerifiedPurchase = false,
    this.likesCount = 0,
    this.rejectionReason,
    this.adminReply,
    this.photos = const [],
    this.publishedAt,
    this.createdAt,
  });

  final String id;
  final ProfileReviewProduct product;
  final String? orderNumber;
  final int rating;
  final String body;
  final bool isVerifiedPurchase;
  final int likesCount;
  final ProfileReviewStatus status;
  final String? rejectionReason;
  final String? adminReply;
  final List<String> photos;
  final DateTime? publishedAt;
  final DateTime? createdAt;

  UserReview toPresentation() {
    return UserReview(
      id: id,
      productId: product.id,
      productSlug: product.slug.isNotEmpty ? product.slug : product.id,
      title: product.name,
      subtitle: status.label,
      imagePath: product.imageUrl,
      rating: rating,
      text: body,
      statusValue: status.value,
      statusLabel: status.label,
      rejectionReason: rejectionReason,
      adminReply: adminReply,
      isVerifiedPurchase: isVerifiedPurchase,
      orderNumber: orderNumber,
      createdAt: createdAt,
    );
  }

  factory ProfileReview.fromJson(Map<String, dynamic> json) {
    final photosJson = json['photos'];
    final photos = photosJson is List
        ? photosJson
            .map((item) => item?.toString().trim() ?? '')
            .where((item) => item.isNotEmpty)
            .map(ProfileReviewProduct._resolveUrl)
            .toList(growable: false)
        : const <String>[];

    return ProfileReview(
      id: '${json['id'] ?? ''}'.trim(),
      product: ProfileReviewProduct.fromJson(
        json['product'] as Map<String, dynamic>?,
      ),
      orderNumber: _nullableString(json['order_number']),
      rating: _parseRating(json['rating']),
      body: (json['body'] ?? json['text'] ?? '').toString().trim(),
      isVerifiedPurchase: json['is_verified_purchase'] == true,
      likesCount: _parseInt(json['likes_count']),
      status: ProfileReviewStatus.fromJson(
        json['status'] as Map<String, dynamic>?,
      ),
      rejectionReason: _nullableString(json['rejection_reason']),
      adminReply: _nullableString(json['admin_reply']),
      photos: photos,
      publishedAt: _parseDate(json['published_at']),
      createdAt: _parseDate(json['created_at']),
    );
  }

  static List<ProfileReview> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(ProfileReview.fromJson)
        .where((item) => item.id.isNotEmpty)
        .toList(growable: false);
  }

  static int _parseRating(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    if (raw.isEmpty || raw == 'string') return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    if (raw.isEmpty || raw == 'string') return null;
    return raw;
  }
}
