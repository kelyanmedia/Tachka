enum PromoCodeStatus {
  active,
  expired,
  used,
}

class PromoCode {
  const PromoCode({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.discountFormatted,
    required this.discountTypeLabel,
    required this.minOrderAmount,
    required this.minOrderFormatted,
    required this.status,
    this.maxUses,
    this.expiresAt,
    this.usedOrderNumber,
  });

  final String id;
  final String code;
  final String title;
  final String description;
  final String discountFormatted;
  final String discountTypeLabel;
  final int minOrderAmount;
  final String minOrderFormatted;
  final PromoCodeStatus status;
  final int? maxUses;
  final DateTime? expiresAt;
  final String? usedOrderNumber;
}
