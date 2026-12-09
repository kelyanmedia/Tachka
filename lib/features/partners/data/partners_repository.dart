import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'models/app_partner.dart';
import 'partners_api.dart';

class PartnersRepository {
  const PartnersRepository(this._api);

  final PartnersApi _api;

  Future<List<AppPartner>> fetchPartners() async {
    try {
      return await _api.fetchPartners();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
