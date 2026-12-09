import 'package:dio/dio.dart';

import '../../auth/data/models/message_response.dart';
import '../../../core/network/api_exception.dart';
import 'models/newsletter_subscribe_request.dart';
import 'newsletter_api.dart';

class NewsletterRepository {
  const NewsletterRepository(this._api);

  final NewsletterApi _api;

  Future<MessageResponse> subscribe(NewsletterSubscribeRequest request) async {
    try {
      return await _api.subscribe(request);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
