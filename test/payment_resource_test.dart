import 'package:carpro_uz/features/orders/data/models/payment_resource.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppPayment reads redirect_url and pending Payme status', () {
    final payment = AppPayment.fromResponse({
      'data': {
        'id': 15,
        'order_id': 42,
        'provider': {'value': 'payme', 'label': 'Payme'},
        'status': {'value': 'pending', 'label': 'Ожидает оплаты'},
        'redirect_url': 'https://checkout.paycom.uz/pay',
        'is_terminal': false,
      },
      'message': 'Платёж инициализирован',
    });

    expect(payment.id, 15);
    expect(payment.providerValue, 'payme');
    expect(payment.redirectUrl, 'https://checkout.paycom.uz/pay');
    expect(payment.isPending, isTrue);
    expect(payment.isPaid, isFalse);
    expect(paymentProviderOpensCheckout('payme'), isTrue);
    expect(paymentProviderOpensCheckout('click'), isTrue);
    expect(paymentProviderOpensCheckout('cod'), isFalse);
  });

  test('AppPayment treats paid and failed labels', () {
    final paid = AppPayment.fromJson({
      'id': 1,
      'status': {'value': 'paid', 'label': 'Оплачен'},
      'is_terminal': true,
    });
    final failed = AppPayment.fromJson({
      'id': 2,
      'status': {'value': 'failed', 'label': 'Ошибка оплаты'},
      'is_terminal': true,
    });

    expect(paid.isPaid, isTrue);
    expect(failed.isFailed, isTrue);
    expect(failed.isPending, isFalse);
  });
}
