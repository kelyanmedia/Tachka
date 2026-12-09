class CartItem {
  const CartItem({
    required this.id,
    required this.productId,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.volumeMl,
    required this.unitPrice,
    required this.quantity,
  });

  final String id;
  final String productId;
  final String title;
  final String subtitle;
  final String imagePath;
  final int volumeMl;
  final int unitPrice;
  final int quantity;

  int get lineTotal => unitPrice * quantity;

  CartItem copyWith({
    int? quantity,
  }) {
    return CartItem(
      id: id,
      productId: productId,
      title: title,
      subtitle: subtitle,
      imagePath: imagePath,
      volumeMl: volumeMl,
      unitPrice: unitPrice,
      quantity: quantity ?? this.quantity,
    );
  }
}
