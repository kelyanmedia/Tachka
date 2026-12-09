import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/feedback_api.dart';
import '../../data/feedback_repository.dart';
import '../../data/models/submit_feedback_request.dart';

final feedbackApiProvider = Provider<FeedbackApi>((ref) {
  return FeedbackApi(ref.watch(dioProvider));
});

final feedbackRepositoryProvider = Provider<FeedbackRepository>((ref) {
  return FeedbackRepository(ref.watch(feedbackApiProvider));
});

Future<String> submitFeedback(
  WidgetRef ref, {
  required String name,
  required String phone,
  required String message,
  String source = 'mobile_app',
}) async {
  final response = await ref.read(feedbackRepositoryProvider).submitFeedback(
        SubmitFeedbackRequest(
          name: name.trim(),
          phone: phone.trim(),
          message: message.trim(),
          source: source,
        ),
      );

  final text = response.message.trim();
  return text.isNotEmpty ? text : 'Заявка принята';
}
