enum UserStatusKind {
  start,
  silver,
  gold,
  unknown;

  bool get showsCarIcon => this != unknown;

  bool get isGold => this == gold;

  static UserStatusKind fromCode(String? raw) {
    final code = raw?.trim().toLowerCase() ?? '';

    return switch (code) {
      'start' || 'старт' || 'bronze' || 'бронза' => UserStatusKind.start,
      'silver' ||
      'серебро' ||
      'priority' ||
      'приоритет' =>
        UserStatusKind.silver,
      'gold' ||
      'золото' ||
      'exclusive' ||
      'эксклюзив' =>
        UserStatusKind.gold,
      _ => UserStatusKind.unknown,
    };
  }
}

class UserStatus {
  const UserStatus({
    required this.kind,
    required this.label,
    this.iconUrl,
  });

  static const start = UserStatus(kind: UserStatusKind.start, label: '');

  final UserStatusKind kind;
  final String label;
  final String? iconUrl;

  bool get isVisible => kind != UserStatusKind.unknown;

  factory UserStatus.fromResponse(Map<String, dynamic> json) {
    final data = json['data'];

    if (data is String) {
      return UserStatus(
        kind: UserStatusKind.fromCode(data),
        label: '',
      );
    }

    final payload = _extractPayload(data, json);

    final nestedStatus = payload['status'];
    if (nestedStatus is Map<String, dynamic>) {
      return UserStatus.fromResponse({'data': nestedStatus});
    }
    if (nestedStatus is String) {
      return UserStatus(
        kind: UserStatusKind.fromCode(nestedStatus),
        label: _readString(payload, const ['label', 'name', 'title']),
        iconUrl: _nullableUrl(payload),
      );
    }

    final nestedTier = payload['tier'];
    if (nestedTier is Map<String, dynamic>) {
      return UserStatus.fromResponse({'data': nestedTier});
    }

    final code = _readString(payload, const [
      'code',
      'value',
      'type',
      'slug',
      'tier',
      'level',
    ]);
    final label = _readString(payload, const [
      'label',
      'name',
      'title',
    ]);

    return UserStatus(
      kind: UserStatusKind.fromCode(code.isEmpty ? label : code),
      label: label,
      iconUrl: _nullableUrl(payload),
    );
  }

  static String? _nullableUrl(Map<String, dynamic> payload) {
    final iconUrl = _readString(payload, const [
      'icon',
      'icon_url',
      'image',
    ]);
    return iconUrl.isEmpty ? null : iconUrl;
  }

  static Map<String, dynamic> _extractPayload(
    dynamic data,
    Map<String, dynamic> root,
  ) {
    if (data is Map<String, dynamic>) {
      return data;
    }

    if (root.containsKey('code') ||
        root.containsKey('value') ||
        root.containsKey('type') ||
        root.containsKey('slug') ||
        root.containsKey('status') ||
        root.containsKey('tier')) {
      return root;
    }

    return const {};
  }

  static String _readString(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];
      if (value == null) continue;

      final normalized = value.toString().trim();
      if (normalized.isNotEmpty) {
        return normalized;
      }
    }

    return '';
  }
}
