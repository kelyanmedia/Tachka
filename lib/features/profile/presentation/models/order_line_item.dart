class OrderLineItem {
  const OrderLineItem({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.volumeMl,
    required this.quantity,
    required this.unitPrice,
    this.productId,
    this.productVariantId,
    this.productSlug,
  });

  final String title;
  final String subtitle;
  final String imagePath;
  final int volumeMl;
  final int quantity;
  final int unitPrice;
  final int? productId;
  final int? productVariantId;
  final String? productSlug;

  bool get canRepeatToCart =>
      productId != null &&
      productId! > 0 &&
      productVariantId != null &&
      productVariantId! > 0;

  int get lineTotal => unitPrice * quantity;
}
