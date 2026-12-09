abstract final class AppConfig {
  static const apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

  static const productionApiBaseUrl = 'https://carpro.uz/api';
  static const websiteBaseUrl = 'https://carpro.uz';

  static String get apiBaseUrl {
    if (apiBaseUrlOverride.isNotEmpty) {
      return _normalizeBaseUrl(apiBaseUrlOverride);
    }

    return productionApiBaseUrl;
  }

  static String productWebUrl(String slugOrId) {
    final id = slugOrId.trim();
    if (id.isEmpty) return websiteBaseUrl;
    return '$websiteBaseUrl/product/$id';
  }

  static String blogWebUrl(String slugOrId) {
    final id = slugOrId.trim();
    if (id.isEmpty) return '$websiteBaseUrl/blog';
    return '$websiteBaseUrl/blog/$id';
  }

  static String resolveMediaUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final origin = Uri.parse(apiBaseUrl).origin;
    return trimmed.startsWith('/') ? '$origin$trimmed' : '$origin/$trimmed';
  }

  static String _normalizeBaseUrl(String url) {
    var normalized = url.trim();
    while (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }
}
