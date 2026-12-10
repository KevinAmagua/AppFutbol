import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../models/match_model.dart';

class DailyMatchesRemoteDataSource {
  const DailyMatchesRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<MatchModel>> getMatchesByDate(DateTime date) async {
    if (ApiConstants.apiKey.isEmpty) {
      throw const ApiFailure(
        message:
            'Configura FOOTBALL_API_KEY para poder consultar los partidos.',
        errorType: 'MissingApiKey',
      );
    }

    final dateString =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.matchesEndpoint,
      queryParameters: <String, String>{
        'date': dateString,
      },
    );

    final matches = response.data?['matches'];
    if (matches is! List) {
      throw const FormatException(
        'La respuesta de partidos tiene un formato inválido.',
      );
    }

    return matches
        .map((match) => MatchModel.fromJson(match as Map<String, dynamic>))
        .toList(growable: false);
  }
}
