import '../../../user_status/data/models/user_status.dart';

class LoyaltyStatusTier {
  const LoyaltyStatusTier({
    required this.slug,
    required this.name,
    required this.discountPercent,
  });

  final String slug;
  final String name;
  final double discountPercent;

  UserStatusKind get kind =>
      UserStatusKind.fromCode(slug.isNotEmpty ? slug : name);

  factory LoyaltyStatusTier.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const LoyaltyStatusTier(
        slug: '',
        name: '',
        discountPercent: 0,
      );
    }

    return LoyaltyStatusTier(
      slug: (json['slug'] ?? '').toString().trim(),
      name: (json['name'] ?? '').toString().trim(),
      discountPercent: _parsePercent(json['discount_percent']),
    );
  }
}

class LoyaltySubscription {
  const LoyaltySubscription({
    required this.expiresAt,
    required this.period,
    required this.isActive,
  });

  final DateTime? expiresAt;
  final String period;
  final bool isActive;

  factory LoyaltySubscription.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const LoyaltySubscription(
        expiresAt: null,
        period: '',
        isActive: false,
      );
    }

    return LoyaltySubscription(
      expiresAt: _parseDate(json['expires_at']),
      period: (json['period'] ?? '').toString().trim(),
      isActive: json['is_active'] == true,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }
}

class LoyaltyStatus {
  const LoyaltyStatus({
    required this.tier,
    required this.discountPercent,
    required this.subscription,
  });

  final LoyaltyStatusTier tier;
  final double discountPercent;
  final LoyaltySubscription subscription;

  double get effectiveDiscountPercent =>
      discountPercent > 0 ? discountPercent : tier.discountPercent;

  UserStatus toUserStatus() {
    final kind = tier.kind == UserStatusKind.unknown
        ? UserStatusKind.start
        : tier.kind;

    return UserStatus(
      kind: kind,
      label: tier.name,
    );
  }

  factory LoyaltyStatus.fromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    final payload = data is Map<String, dynamic> ? data : json;

    final tierJson = payload['tier'];
    final subscriptionJson = payload['subscription'];

    return LoyaltyStatus(
      tier: LoyaltyStatusTier.fromJson(
        tierJson is Map<String, dynamic> ? tierJson : null,
      ),
      discountPercent: _parsePercent(payload['discount_percent']),
      subscription: LoyaltySubscription.fromJson(
        subscriptionJson is Map<String, dynamic> ? subscriptionJson : null,
      ),
    );
  }
}

double _parsePercent(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
