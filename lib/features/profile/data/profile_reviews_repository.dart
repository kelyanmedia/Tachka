import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'models/profile_review.dart';
import 'profile_reviews_api.dart';

class ProfileReviewsRepository {
  const ProfileReviewsRepository(this._api);

  final ProfileReviewsApi _api;

  Future<List<ProfileReview>> fetchReviews({int page = 1}) async {
    try {
      return await _api.fetchReviews(page: page);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
