import 'package:dio/dio.dart';

import '../models/app_notification.dart';
import 'models/notifications_page_result.dart';

abstract final class NotificationsEndpoints {
  static const notifications = '/v1/notifications';
  static const readAll = '/v1/notifications/read-all';

  static String read(String id) => '$notifications/$id/read';
}

class NotificationsQuery {
  const NotificationsQuery({
    this.filter = NotificationFilter.all,
  });

  final NotificationFilter filter;

  Map<String, dynamic> toQueryParameters() {
    final params = <String, dynamic>{};

    switch (filter) {
      case NotificationFilter.orderStatus:
        params['type'] = 'order_status';
      case NotificationFilter.promotions:
        params['type'] = 'promotion';
      case NotificationFilter.all:
        break;
    }

    return params;
  }
}

class NotificationsApi {
  const NotificationsApi(this._dio);

  final Dio _dio;

  Future<NotificationsPageResult> fetchNotifications(
    NotificationsQuery query,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      NotificationsEndpoints.notifications,
      queryParameters: query.toQueryParameters(),
    );

    return NotificationsPageResult.fromJson(response.data ?? {});
  }

  Future<void> markAsRead(String id) async {
    await _dio.post<void>(NotificationsEndpoints.read(id));
  }

  Future<void> markAllAsRead() async {
    await _dio.post<void>(NotificationsEndpoints.readAll);
  }
}
