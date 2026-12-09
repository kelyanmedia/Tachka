import '../../models/app_notification.dart';

class NotificationsPageResult {
  const NotificationsPageResult({
    required this.notifications,
    required this.unreadCount,
  });

  final List<AppNotification> notifications;
  final int unreadCount;

  factory NotificationsPageResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final unread = json['unread'];

    return NotificationsPageResult(
      notifications: data is List
          ? data
              .whereType<Map<String, dynamic>>()
              .map(AppNotification.fromJson)
              .toList()
          : const [],
      unreadCount: unread is int ? unread : int.tryParse('$unread') ?? 0,
    );
  }
}
