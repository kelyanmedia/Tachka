import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../models/app_notification.dart';
import 'models/notifications_page_result.dart';
import 'notifications_api.dart';

class NotificationsRepository {
  const NotificationsRepository(this._api);

  final NotificationsApi _api;

  Future<NotificationsPageResult> fetchNotifications(
    NotificationsQuery query,
  ) async {
    try {
      final result = await _api.fetchNotifications(query);
      if (query.filter == NotificationFilter.all) {
        return result;
      }

      return NotificationsPageResult(
        notifications: _filterByType(result.notifications, query.filter),
        unreadCount: result.unreadCount,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _api.markAsRead(id);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _api.markAllAsRead();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  List<AppNotification> _filterByType(
    List<AppNotification> notifications,
    NotificationFilter filter,
  ) {
    return notifications.where((notification) {
      return switch (filter) {
        NotificationFilter.orderStatus =>
          notification.type == NotificationType.orderStatus,
        NotificationFilter.promotions =>
          notification.type == NotificationType.promotion,
        NotificationFilter.all => true,
      };
    }).toList();
  }
}
