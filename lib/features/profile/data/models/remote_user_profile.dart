import '../../../../core/config/app_config.dart';
import '../../../../core/json/json_parsers.dart';
import '../../presentation/models/user_profile.dart';

class RemoteUserProfile {
  const RemoteUserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.emailVerified,
    required this.phoneVerified,
    required this.birthday,
    required this.avatar,
    required this.locale,
    required this.subscribeNews,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final bool emailVerified;
  final bool phoneVerified;
  final DateTime? birthday;
  final String? avatar;
  final String locale;
  final bool subscribeNews;
  final DateTime? createdAt;

  UserProfile toUserProfile() {
    return UserProfile(
      fullName: name,
      birthDate: birthday,
      phone: phone,
      email: email,
      avatarPath: avatar,
    );
  }

  factory RemoteUserProfile.fromJson(Map<String, dynamic> json) {
    final user = JsonParsers.asMap(json['user']) ?? json;
    return RemoteUserProfile(
      id: (user['id'] ?? json['id'] ?? '').toString().trim(),
      name: (user['name'] ?? json['name'] ?? '').toString().trim(),
      email: (user['email'] ?? json['email'] ?? '').toString().trim(),
      phone: (user['phone'] ?? json['phone'] ?? '').toString().trim(),
      emailVerified: user['email_verified'] == true ||
          json['email_verified'] == true,
      phoneVerified: user['phone_verified'] == true ||
          json['phone_verified'] == true,
      birthday: _parseDate(user['birthday'] ?? json['birthday']),
      avatar: _parseAvatar(user) ?? _parseAvatar(json),
      locale: (user['locale'] ?? json['locale'] ?? '').toString().trim(),
      subscribeNews:
          user['subscribe_news'] == true || json['subscribe_news'] == true,
      createdAt: _parseDate(user['created_at'] ?? json['created_at']),
    );
  }

  factory RemoteUserProfile.fromResponse(Map<String, dynamic> json) {
    final data = JsonParsers.asMap(json['data']);
    if (data != null) {
      return RemoteUserProfile.fromJson(data);
    }
    return RemoteUserProfile.fromJson(json);
  }

  static String? _parseAvatar(Map<String, dynamic> json) {
    for (final key in const [
      'avatar_url',
      'photo_url',
      'profile_photo_url',
      'avatar',
      'photo',
      'image',
    ]) {
      final resolved = _resolveAvatarValue(json[key]);
      if (resolved != null) return resolved;
    }
    return null;
  }

  static String? _resolveAvatarValue(Object? raw) {
    if (raw == null) return null;
    if (raw is String) return _resolveAvatarUrl(raw);

    final map = JsonParsers.asMap(raw);
    if (map == null) return null;

    for (final key in const [
      'url',
      'original_url',
      'preview_url',
      'full_url',
      'path',
      'src',
      'original',
      'large',
      'full',
      'thumb',
      'thumbnail',
    ]) {
      final nested = map[key];
      if (nested is String) {
        final resolved = _resolveAvatarUrl(nested);
        if (resolved != null) return resolved;
      }
    }
    return null;
  }

  static String? _resolveAvatarUrl(String? value) {
    var trimmed = (value ?? '').replaceAll(RegExp(r'\s+'), '');
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    if (trimmed.startsWith('{') || trimmed.startsWith('Instance of')) {
      return null;
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final isImageFile = RegExp(
      r'\.(jpe?g|png|webp|gif|bmp|heic)$',
      caseSensitive: false,
    ).hasMatch(trimmed);

    if (!trimmed.contains('/') && isImageFile) {
      trimmed = '/storage/avatars/$trimmed';
    } else if (trimmed.startsWith('avatars/')) {
      trimmed = '/storage/$trimmed';
    }

    final resolved = AppConfig.resolveMediaUrl(trimmed);
    return resolved.isEmpty ? null : resolved;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    final raw = value.toString().trim();
    if (raw.isEmpty) return null;

    final parsed = DateTime.tryParse(raw);
    if (parsed != null) return parsed;

    // dd.MM.yyyy fallback
    final parts = raw.split(RegExp(r'[./-]'));
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }

    return null;
  }
}
