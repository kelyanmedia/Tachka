import 'package:dio/dio.dart';

import '../../auth/data/models/message_response.dart';
import '../../../core/network/api_exception.dart';
import 'feedback_api.dart';
import 'models/submit_feedback_request.dart';

class FeedbackRepository {
  const FeedbackRepository(this._api);

  final FeedbackApi _api;

  Future<MessageResponse> submitFeedback(SubmitFeedbackRequest request) async {
    try {
      return await _api.submitFeedback(request);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
