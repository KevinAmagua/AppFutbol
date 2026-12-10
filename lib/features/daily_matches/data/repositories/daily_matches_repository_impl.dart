import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/match_entity.dart';
import '../../domain/repositories/daily_matches_repository.dart';
import '../datasources/daily_matches_remote_datasource.dart';

class DailyMatchesRepositoryImpl implements DailyMatchesRepository {
  const DailyMatchesRepositoryImpl(this._dataSource);

  final DailyMatchesRemoteDataSource _dataSource;

  @override
  Future<List<MatchEntity>> getMatchesByDate(DateTime date) async {
    try {
      return await _dataSource.getMatchesByDate(date);
    } on DioException catch (error) {
      debugPrint(
        'Error al cargar partidos: tipo=${error.type}, '
        'mensaje=${error.message}, statusCode=${error.response?.statusCode}',
      );
      throw ApiFailure(
        message: 'No se pudieron cargar los partidos. Comprueba tu conexión e inténtalo de nuevo.',
        errorType: error.type.name,
        statusCode: error.response?.statusCode,
      );
    } on ApiFailure catch (error) {
      debugPrint(
        'Error al cargar partidos: tipo=${error.errorType}, '
        'statusCode=${error.statusCode}',
      );
      rethrow;
    } catch (error) {
      debugPrint(
        'Error al cargar partidos: tipo=${error.runtimeType}, detalle=$error',
      );
      throw ApiFailure(
        message:
            'No se pudieron cargar los partidos. Inténtalo de nuevo más tarde.',
        errorType: error.runtimeType.toString(),
      );
    }
  }
}
