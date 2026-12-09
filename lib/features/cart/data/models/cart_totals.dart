import '../../../../core/json/json_parsers.dart';
import 'money_amount.dart';

class CartTotals {
  const CartTotals({
    required this.subtotal,
    required this.flashDiscount,
    required this.loyaltyDiscount,
    required this.promoDiscount,
    required this.discountTotal,
    required this.grandTotal,
  });

  final MoneyAmount subtotal;
  final MoneyAmount flashDiscount;
  final MoneyAmount loyaltyDiscount;
  final MoneyAmount promoDiscount;
  final MoneyAmount discountTotal;
  final MoneyAmount grandTotal;

  /// List price is higher than the payable total, so a cart discount applies.
  bool get hasListDiscount {
    final list = subtotal.amountValue;
    final payable = grandTotal.amountValue;
    return list > payable && payable >= 0;
  }

  /// Scales [amount] by the same rate the server used for [grandTotal].
  int priceAfterDiscount(int amount) {
    if (amount <= 0 || !hasListDiscount) return amount;
    final list = subtotal.amountValue;
    return (amount * grandTotal.amountValue / list).round();
  }

  factory CartTotals.fromJson(Object? raw) {
    final json = JsonParsers.asMap(raw);
    if (json == null) {
      return CartTotals.empty();
    }

    return CartTotals(
      subtotal: MoneyAmount.fromJson(json['subtotal']),
      flashDiscount: MoneyAmount.fromJson(json['flash_discount']),
      loyaltyDiscount: MoneyAmount.fromJson(json['loyalty_discount']),
      promoDiscount: MoneyAmount.fromJson(json['promo_discount']),
      discountTotal: MoneyAmount.fromJson(json['discount_total']),
      grandTotal: MoneyAmount.fromJson(json['grand_total']),
    );
  }

  factory CartTotals.empty() {
    const zero = MoneyAmount(amount: '0', currency: 'UZS', formatted: '0');
    return const CartTotals(
      subtotal: zero,
      flashDiscount: zero,
      loyaltyDiscount: zero,
      promoDiscount: zero,
      discountTotal: zero,
      grandTotal: zero,
    );
  }
}
