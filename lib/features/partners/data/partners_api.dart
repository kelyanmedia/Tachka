import 'package:dio/dio.dart';

import 'models/app_partner.dart';

abstract final class PartnersEndpoints {
  static const partners = '/v1/partners';
}

class PartnersApi {
  const PartnersApi(this._dio);

  final Dio _dio;

  Future<List<AppPartner>> fetchPartners() async {
    final response =
        await _dio.get<Map<String, dynamic>>(PartnersEndpoints.partners);

    return AppPartner.listFromResponse(response.data ?? {});
  }
}
