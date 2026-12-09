import '../../../../core/json/json_parsers.dart';
import 'cart_totals.dart';
import 'remote_cart_item.dart';

class CartSnapshot {
  const CartSnapshot({
    required this.id,
    required this.currency,
    required this.items,
    required this.totals,
    required this.itemCount,
    required this.promoCodeId,
    this.promoCode = '',
  });

  final int id;
  final String currency;
  final List<RemoteCartItem> items;
  final CartTotals totals;
  final int itemCount;
  final int promoCodeId;
  final String promoCode;

  /// Pieces actually in the cart. Prefer this over [itemCount], which can
  /// stay stale or count a merged guest cart twice.
  int get quantityCount {
    if (items.isEmpty) return 0;
    var total = 0;
    for (final item in items) {
      if (item.quantity > 0) total += item.quantity;
    }
    return total;
  }

  CartSnapshot copyWith({
    int? id,
    String? currency,
    List<RemoteCartItem>? items,
    CartTotals? totals,
    int? itemCount,
    int? promoCodeId,
    String? promoCode,
  }) {
    return CartSnapshot(
      id: id ?? this.id,
      currency: currency ?? this.currency,
      items: items ?? this.items,
      totals: totals ?? this.totals,
      itemCount: itemCount ?? this.itemCount,
      promoCodeId: promoCodeId ?? this.promoCodeId,
      promoCode: promoCode ?? this.promoCode,
    );
  }

  /// Keeps the user's current on-screen order when the API returns items
  /// reshuffled after quantity updates.
  CartSnapshot withStableItemOrder(CartSnapshot? previous) {
    if (previous == null || previous.items.isEmpty || items.isEmpty) {
      return this;
    }

    final byId = <int, RemoteCartItem>{
      for (final item in items) item.id: item,
    };
    final ordered = <RemoteCartItem>[];

    for (final old in previous.items) {
      final updated = byId.remove(old.id);
      if (updated != null) {
        ordered.add(updated);
      }
    }
    ordered.addAll(byId.values);

    final resolvedPromoCode = promoCode.trim().isNotEmpty
        ? promoCode
        : (previous.promoCode.trim().isNotEmpty && promoCodeId > 0
            ? previous.promoCode
            : promoCode);

    return copyWith(items: ordered, promoCode: resolvedPromoCode);
  }

  factory CartSnapshot.fromJson(Map<String, dynamic> json) {
    final data = JsonParsers.asMap(json['data']) ?? json;
    final itemsJson = data['items'];

    final promoCode = _readString(data['promo_code']) ??
        _readString(data['promocode']) ??
        _readString(data['promo_code_code']) ??
        '';

    return CartSnapshot(
      id: JsonParsers.asInt(data['id']),
      currency: JsonParsers.asString(data['currency'], fallback: 'UZS'),
      items: itemsJson is List
          ? itemsJson
              .whereType<Map>()
              .map((item) => RemoteCartItem.fromJson(
                    JsonParsers.asMap(item) ?? const <String, dynamic>{},
                  ))
              .toList()
          : const [],
      totals: CartTotals.fromJson(data['totals']),
      itemCount: JsonParsers.asInt(data['item_count']),
      promoCodeId: JsonParsers.asInt(data['promo_code_id']),
      promoCode: promoCode,
    );
  }

  static String? _readString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}

class CartFetchResult {
  const CartFetchResult({
    required this.cart,
    this.guestToken,
  });

  final CartSnapshot cart;
  final String? guestToken;

  factory CartFetchResult.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] as Map<String, dynamic>? ?? {};
    final guestToken = meta['guest_token'] as String?;

    return CartFetchResult(
      cart: CartSnapshot.fromJson(json),
      guestToken: guestToken != null && guestToken.isNotEmpty
          ? guestToken
          : null,
    );
  }
}
