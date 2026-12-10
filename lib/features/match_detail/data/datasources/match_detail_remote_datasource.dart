import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../models/match_detail_model.dart';

class MatchDetailRemoteDataSource {
  const MatchDetailRemoteDataSource(this._dio);

  final Dio _dio;

  Future<MatchDetailModel> getMatchDetail(int matchId) async {
    if (ApiConstants.apiKey.isEmpty) {
      throw const ApiFailure(
        message: 'Configura FOOTBALL_API_KEY para poder consultar el detalle del partido.',
        errorType: 'MissingApiKey',
      );
    }

    final response = await _dio.get<Map<String, dynamic>>(
      '${ApiConstants.matchesEndpoint}/$matchId',
    );
    final match = response.data;
    if (match == null) {
      throw const FormatException('La respuesta del partido está vacía.');
    }

    return MatchDetailModel.fromJson(match);
  }
}
