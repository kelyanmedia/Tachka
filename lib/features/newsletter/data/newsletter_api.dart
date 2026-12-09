import 'package:dio/dio.dart';

import '../../auth/data/models/message_response.dart';
import 'models/newsletter_subscribe_request.dart';

abstract final class NewsletterEndpoints {
  static const subscribe = '/v1/newsletter/subscribe';
}

class NewsletterApi {
  const NewsletterApi(this._dio);

  final Dio _dio;

  Future<MessageResponse> subscribe(NewsletterSubscribeRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      NewsletterEndpoints.subscribe,
      data: request.toJson(),
    );

    return MessageResponse.fromJson(response.data ?? {});
  }
}
