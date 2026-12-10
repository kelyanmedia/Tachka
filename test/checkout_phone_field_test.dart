import 'package:carpro_uz/features/checkout/presentation/widgets/checkout_phone_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phone_form_field/phone_form_field.dart';

void main() {
  group('CheckoutPhoneField.parse', () {
    test('empty → default country, no digits', () {
      final phone = CheckoutPhoneField.parse('');
      expect(phone.isoCode, IsoCode.UZ);
      expect(phone.nsn, '');
      expect(CheckoutPhoneField.format(phone), '');
    });

    test('international Uzbek number', () {
      final phone = CheckoutPhoneField.parse('+998901112233');
      expect(phone.isoCode, IsoCode.UZ);
      expect(phone.nsn, '901112233');
      expect(CheckoutPhoneField.format(phone), '+998901112233');
    });

    test('bare national number defaults to Uzbekistan', () {
      final phone = CheckoutPhoneField.parse('937239333');
      expect(phone.isoCode, IsoCode.UZ);
      expect(CheckoutPhoneField.format(phone), '+998937239333');
    });

    test('country code without plus', () {
      final phone = CheckoutPhoneField.parse('998901112233');
      expect(phone.isoCode, IsoCode.UZ);
      expect(phone.nsn, '901112233');
    });

    test('other countries keep their code', () {
      expect(CheckoutPhoneField.parse('+79161234567').isoCode, IsoCode.RU);
      expect(CheckoutPhoneField.parse('+77011234567').isoCode, IsoCode.KZ);
      expect(CheckoutPhoneField.parse('+4915112345678').isoCode, IsoCode.DE);
      expect(
        CheckoutPhoneField.format(CheckoutPhoneField.parse('+79161234567')),
        '+79161234567',
      );
    });
  });

  group('CheckoutPhoneField.isValid', () {
    test('accepts valid numbers of any country', () {
      expect(CheckoutPhoneField.isValid('+998901112233'), isTrue);
      expect(CheckoutPhoneField.isValid('+79161234567'), isTrue);
    });

    test('rejects empty and too short numbers', () {
      expect(CheckoutPhoneField.isValid(''), isFalse);
      expect(CheckoutPhoneField.isValid('+99890'), isFalse);
    });
  });
}
