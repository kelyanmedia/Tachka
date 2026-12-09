class FavoriteToggleResult {
  const FavoriteToggleResult({required this.inWishlist});

  final bool inWishlist;

  factory FavoriteToggleResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      return const FavoriteToggleResult(inWishlist: false);
    }

    return FavoriteToggleResult(
      inWishlist: data['in_wishlist'] as bool? ?? false,
    );
  }
}
