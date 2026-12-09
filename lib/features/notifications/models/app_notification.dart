import '../../../core/config/app_config.dart';

enum NotificationType {
  promotion,
  orderStatus,
}

enum NotificationFilter {
  all,
  orderStatus,
  promotions,
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    this.titleKey,
    this.descriptionKey,
    this.title,
    this.description,
    required this.date,
    this.imagePath,
    this.isRead = false,
  });

  final String id;
  final NotificationType type;
  final String? titleKey;
  final String? descriptionKey;
  final String? title;
  final String? description;
  final String date;
  final String? imagePath;
  final bool isRead;

  AppNotification copyWith({
    String? id,
    NotificationType? type,
    String? titleKey,
    String? descriptionKey,
    String? title,
    String? description,
    String? date,
    String? imagePath,
    bool? isRead,
  }) {
    return AppNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      titleKey: titleKey ?? this.titleKey,
      descriptionKey: descriptionKey ?? this.descriptionKey,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      imagePath: imagePath ?? this.imagePath,
      isRead: isRead ?? this.isRead,
    );
  }

  bool get isNetworkImage {
    final path = imagePath;
    if (path == null || path.isEmpty) {
      return false;
    }
    return path.startsWith('http://') || path.startsWith('https://');
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final payload = _parsePayload(json['data']);

    return AppNotification(
      id: '${json['id'] ?? ''}',
      type: _parseType(json['type']),
      title: payload.title,
      description: payload.description,
      date: _formatDate(json['created_at']),
      imagePath: payload.imagePath,
      isRead: _isRead(json['read_at']),
    );
  }

  static NotificationType _parseType(dynamic value) {
    final normalized = value?.toString().trim().toLowerCase() ?? '';
    switch (normalized) {
      case 'order':
      case 'orders':
      case 'order_status':
      case 'order-status':
      case 'orderstatus':
        return NotificationType.orderStatus;
      default:
        return NotificationType.promotion;
    }
  }

  static bool _isRead(dynamic value) {
    if (value == null) {
      return false;
    }

    return value.toString().trim().isNotEmpty;
  }

  static _NotificationPayload _parsePayload(dynamic value) {
    if (value is! List || value.isEmpty) {
      return const _NotificationPayload();
    }

    final textParts = <String>[];
    String? imagePath;

    for (final item in value) {
      final text = item?.toString().trim() ?? '';
      if (text.isEmpty) {
        continue;
      }

      if (_looksLikeUrl(text)) {
        imagePath ??= _resolveImage(text);
        continue;
      }

      textParts.add(text);
    }

    return _NotificationPayload(
      title: textParts.isNotEmpty ? textParts.first : null,
      description: textParts.length > 1 ? textParts.sublist(1).join('\n') : null,
      imagePath: imagePath,
    );
  }

  static bool _looksLikeUrl(String value) {
    return value.startsWith('http://') ||
        value.startsWith('https://') ||
        value.startsWith('/');
  }

  static String _formatDate(dynamic value) {
    if (value == null) {
      return '';
    }

    final raw = value.toString().trim();
    if (raw.isEmpty) {
      return '';
    }

    final parsed = DateTime.tryParse(raw);
    if (parsed != null) {
      final local = parsed.toLocal();
      final day = local.day.toString().padLeft(2, '0');
      final month = local.month.toString().padLeft(2, '0');
      return '$day.$month.${local.year}';
    }

    return raw;
  }

  static String? _resolveImage(String value) {
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    final origin = Uri.parse(AppConfig.apiBaseUrl).origin;
    return value.startsWith('/') ? '$origin$value' : '$origin/$value';
  }
}

class _NotificationPayload {
  const _NotificationPayload({
    this.title,
    this.description,
    this.imagePath,
  });

  final String? title;
  final String? description;
  final String? imagePath;
}
