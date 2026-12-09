import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/models/newsletter_subscribe_request.dart';
import '../../data/newsletter_api.dart';
import '../../data/newsletter_repository.dart';

final newsletterApiProvider = Provider<NewsletterApi>((ref) {
  return NewsletterApi(ref.watch(dioProvider));
});

final newsletterRepositoryProvider = Provider<NewsletterRepository>((ref) {
  return NewsletterRepository(ref.watch(newsletterApiProvider));
});

Future<String> subscribeToNewsletter(
  WidgetRef ref, {
  required String email,
  required String phone,
}) async {
  final response = await ref.read(newsletterRepositoryProvider).subscribe(
        NewsletterSubscribeRequest(
          email: email.trim(),
          phone: phone.trim(),
        ),
      );

  final message = response.message.trim();
  return message.isNotEmpty ? message : 'Вы подписаны';
}
