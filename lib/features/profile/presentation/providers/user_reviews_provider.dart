import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/profile_reviews_api.dart';
import '../../data/profile_reviews_repository.dart';
import '../models/user_review.dart';

final profileReviewsApiProvider = Provider<ProfileReviewsApi>((ref) {
  return ProfileReviewsApi(ref.watch(dioProvider));
});

final profileReviewsRepositoryProvider =
    Provider<ProfileReviewsRepository>((ref) {
  return ProfileReviewsRepository(ref.watch(profileReviewsApiProvider));
});

final userReviewsProvider = FutureProvider<List<UserReview>>((ref) async {
  final items =
      await ref.read(profileReviewsRepositoryProvider).fetchReviews();
  return items.map((item) => item.toPresentation()).toList(growable: false);
});
