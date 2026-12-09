class UserReview {
  const UserReview({
    required this.id,
    required this.productId,
    required this.productSlug,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.rating,
    required this.text,
    this.statusValue = '',
    this.statusLabel = '',
    this.rejectionReason,
    this.adminReply,
    this.isVerifiedPurchase = false,
    this.orderNumber,
    this.createdAt,
  });

  final String id;
  final String productId;
  final String productSlug;
  final String title;
  final String subtitle;
  final String imagePath;
  final int rating;
  final String text;
  final String statusValue;
  final String statusLabel;
  final String? rejectionReason;
  final String? adminReply;
  final bool isVerifiedPurchase;
  final String? orderNumber;
  final DateTime? createdAt;

  bool get isNetworkImage {
    final path = imagePath.trim();
    return path.startsWith('http://') || path.startsWith('https://');
  }

  bool get isPending =>
      statusValue.toLowerCase().contains('moderat') ||
      statusValue.toLowerCase() == 'pending';

  bool get isRejected =>
      statusValue.toLowerCase().contains('reject') ||
      statusValue.toLowerCase() == 'declined';
}
