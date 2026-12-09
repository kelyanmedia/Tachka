class AddCartItemRequest {
  const AddCartItemRequest({
    required this.productId,
    this.productVariantId,
    required this.quantity,
  });

  final int productId;
  final int? productVariantId;
  final int quantity;

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      if (productVariantId != null && productVariantId! > 0)
        'product_variant_id': productVariantId,
      'quantity': quantity,
    };
  }
}
