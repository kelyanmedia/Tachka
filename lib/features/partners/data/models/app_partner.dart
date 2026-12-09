import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';

class AppPartner {
  const AppPartner({
    required this.name,
    required this.description,
    required this.logo,
    required this.color,
    required this.websiteUrl,
  });

  final String name;
  final String description;
  final String logo;
  final String color;
  final String websiteUrl;

  String get logoUrl => _resolveUrl(logo);

  bool get isSvgLogo {
    final path = Uri.tryParse(logoUrl)?.path ?? logoUrl;
    return path.toLowerCase().endsWith('.svg');
  }

  Color? get backgroundColor => _parseColor(color);

  factory AppPartner.fromJson(Map<String, dynamic> json) {
    return AppPartner(
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      logo: json['logo'] as String? ?? '',
      color: json['color'] as String? ?? '',
      websiteUrl: json['website_url'] as String? ?? '',
    );
  }

  static List<AppPartner> listFromResponse(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];

    return data
        .whereType<Map<String, dynamic>>()
        .map(AppPartner.fromJson)
        .toList();
  }

  static String _resolveUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return trimmed;
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final origin = Uri.parse(AppConfig.apiBaseUrl).origin;
    return trimmed.startsWith('/') ? '$origin$trimmed' : '$origin/$trimmed';
  }

  static Color? _parseColor(String value) {
    var hex = value.trim().replaceFirst('#', '');
    if (hex.isEmpty) return null;
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    if (hex.length != 8) return null;

    final parsed = int.tryParse(hex, radix: 16);
    if (parsed == null) return null;

    return Color(parsed);
  }
}
