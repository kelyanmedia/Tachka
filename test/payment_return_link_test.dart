import 'package:carpro_uz/core/navigation/payment_return_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('payment return link reads payment id and order number', () {
    final uri = Uri.parse(
      'carpro://payment?payment_id=57&order=CP-000057',
    );

    expect(isPaymentReturnLink(uri), isTrue);
    expect(paymentReturnId(uri), 57);
    expect(paymentReturnOrderNumber(uri), 'CP-000057');
  });

  test('website checkout url is not an app return link', () {
    final uri = Uri.parse(
      'https://carpro.uz/checkout/click/CP-000057?signature=abc',
    );

    expect(isPaymentReturnLink(uri), isFalse);
    expect(paymentReturnId(uri), isNull);
  });
}
