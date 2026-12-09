import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/network/dio_provider.dart';
import '../data/notifications_api.dart';
import '../data/notifications_repository.dart';
import '../data/models/notifications_page_result.dart';
import '../models/app_notification.dart';

final notificationsApiProvider = Provider<NotificationsApi>((ref) {
  return NotificationsApi(ref.watch(dioProvider));
});

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return NotificationsRepository(ref.watch(notificationsApiProvider));
});

final notificationFilterProvider =
    StateProvider<NotificationFilter>((ref) => NotificationFilter.all);

final notificationsProvider =
    FutureProvider<NotificationsPageResult>((ref) async {
  final filter = ref.watch(notificationFilterProvider);
  return ref.read(notificationsRepositoryProvider).fetchNotifications(
        NotificationsQuery(filter: filter),
      );
});

final filteredNotificationsProvider = Provider<AsyncValue<List<AppNotification>>>(
  (ref) {
    return ref.watch(notificationsProvider).whenData(
          (result) => result.notifications,
        );
  },
);

final unreadNotificationsCountProvider = Provider<AsyncValue<int>>((ref) {
  return ref.watch(notificationsProvider).whenData(
        (result) => result.unreadCount,
      );
});

Future<void> markNotificationAsRead(WidgetRef ref, String id) async {
  await ref.read(notificationsRepositoryProvider).markAsRead(id);
  ref.invalidate(notificationsProvider);
  ref.invalidate(unreadNotificationsCountProvider);
}

Future<void> markAllNotificationsAsRead(WidgetRef ref) async {
  await ref.read(notificationsRepositoryProvider).markAllAsRead();
  ref.invalidate(notificationsProvider);
  ref.invalidate(unreadNotificationsCountProvider);
}
