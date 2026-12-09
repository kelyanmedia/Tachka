import 'package:dio/dio.dart';

import 'models/profile_review.dart';

abstract final class ProfileReviewsEndpoints {
  static const reviews = '/v1/profile/reviews';
}

class ProfileReviewsApi {
  const ProfileReviewsApi(this._dio);

  final Dio _dio;

  Future<List<ProfileReview>> fetchReviews({int page = 1}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ProfileReviewsEndpoints.reviews,
      queryParameters: {'page': page},
    );

    return ProfileReview.listFromResponse(response.data ?? {});
  }
}
