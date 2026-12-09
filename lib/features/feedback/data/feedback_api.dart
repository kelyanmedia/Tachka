import 'package:dio/dio.dart';

import '../../auth/data/models/message_response.dart';
import 'models/submit_feedback_request.dart';

abstract final class FeedbackEndpoints {
  static const feedback = '/v1/feedback';
}

class FeedbackApi {
  const FeedbackApi(this._dio);

  final Dio _dio;

  Future<MessageResponse> submitFeedback(SubmitFeedbackRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      FeedbackEndpoints.feedback,
      data: request.toJson(),
    );

    return MessageResponse.fromJson(response.data ?? {});
  }
}
