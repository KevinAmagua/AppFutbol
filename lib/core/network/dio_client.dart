import 'package:dio/dio.dart';

import '../constants/api_constants.dart';

class DioClient {
  const DioClient._();

  static Dio create() {
    return Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        headers: <String, dynamic>{
          if (ApiConstants.apiKey.isNotEmpty)
            ApiConstants.authHeader: ApiConstants.apiKey,
          'Accept': 'application/json',
        },
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
      ),
    );
  }
}
