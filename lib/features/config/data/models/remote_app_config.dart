class RemotePaymentMethod {
  const RemotePaymentMethod({
    required this.code,
    required this.label,
    this.logoUrl = '',
  });

  final String code;
  final String label;
  final String logoUrl;

  factory RemotePaymentMethod.fromJson(Map<String, dynamic> json) {
    return RemotePaymentMethod(
      code: json['code']?.toString().trim() ??
          json['slug']?.toString().trim() ??
          '',
      label: json['label']?.toString().trim() ??
          json['name']?.toString().trim() ??
          json['title']?.toString().trim() ??
          '',
      logoUrl: json['logo']?.toString().trim() ??
          json['logo_url']?.toString().trim() ??
          json['icon']?.toString().trim() ??
          '',
    );
  }
}

class RemoteAppConfig {
  const RemoteAppConfig({
    required this.locales,
    required this.defaultLocale,
    required this.currency,
    required this.paymentMethods,
    required this.maintenance,
    required this.minAppVersion,
    required this.brandName,
    required this.supportPhone,
  });

  final List<String> locales;
  final String defaultLocale;
  final String currency;
  final List<RemotePaymentMethod> paymentMethods;
  final String maintenance;
  final String minAppVersion;
  final String brandName;
  final String supportPhone;

  bool get isMaintenanceMode {
    final value = maintenance.trim().toLowerCase();
    return value.isNotEmpty && value != 'false' && value != '0';
  }

  factory RemoteAppConfig.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};

    return RemoteAppConfig(
      locales: _parseStringList(data['locales']),
      defaultLocale: data['default_locale'] as String? ?? 'ru',
      currency: data['currency'] as String? ?? 'UZS',
      paymentMethods: _parsePaymentMethods(data['payment_methods']),
      maintenance: data['maintenance']?.toString() ?? '',
      minAppVersion: data['min_app_version'] as String? ?? '',
      brandName: data['brand_name'] as String? ?? '',
      supportPhone: data['support_phone'] as String? ?? '',
    );
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is! List) return const [];

    return value
        .map((item) {
          if (item is String) return item.trim();
          if (item is Map) {
            return (item['code'] ?? item['locale'] ?? '').toString().trim();
          }
          return '';
        })
        .where((item) => item.isNotEmpty)
        .toList();
  }

  static List<RemotePaymentMethod> _parsePaymentMethods(dynamic value) {
    if (value is! List) return const [];

    return value
        .whereType<Map>()
        .map((item) => RemotePaymentMethod.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .where((method) => method.code.isNotEmpty || method.label.isNotEmpty)
        .toList();
  }
}
