import 'package:carpro_uz/features/partners/data/models/app_partner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppPartner parses /v1/partners response', () {
    final partners = AppPartner.listFromResponse({
      'data': [
        {
          'name': 'Octobank',
          'description': 'Payment partner',
          'logo': '/storage/partners/octobank.png',
          'color': '#1A1A1A',
          'website_url': 'https://octobank.uz',
        },
      ],
    });

    expect(partners, hasLength(1));
    expect(partners.first.name, 'Octobank');
    expect(partners.first.description, 'Payment partner');
    expect(partners.first.websiteUrl, 'https://octobank.uz');
    expect(partners.first.logoUrl, endsWith('/storage/partners/octobank.png'));
    expect(partners.first.backgroundColor, const Color(0xFF1A1A1A));
    expect(partners.first.isSvgLogo, isFalse);
  });

  test('AppPartner detects svg logos from CDN hashed urls', () {
    final partner = AppPartner.fromJson({
      'name': 'GTECHNIQ',
      'description': '',
      'logo': 'https://carpro.uz/build/assets/gtechniq-CC6XAFPu.svg',
      'color': '#fe0000',
      'website_url': null,
    });

    expect(partner.isSvgLogo, isTrue);
  });

  test('AppPartner.listFromResponse returns empty list for missing data', () {
    expect(AppPartner.listFromResponse({}), isEmpty);
  });
}
