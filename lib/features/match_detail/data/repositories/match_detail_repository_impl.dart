import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/match_detail_entity.dart';
import '../../domain/repositories/match_detail_repository.dart';
import '../datasources/match_detail_remote_datasource.dart';

class MatchDetailRepositoryImpl implements MatchDetailRepository {
  const MatchDetailRepositoryImpl(this._dataSource);

  final MatchDetailRemoteDataSource _dataSource;

  @override
  Future<MatchDetailEntity> getMatchDetail(int matchId) async {
    try {
      return await _dataSource.getMatchDetail(matchId);
    } on DioException catch (error) {
      debugPrint(
        'Error al cargar detalle del partido: tipo=${error.type}, '
        'mensaje=${error.message}, statusCode=${error.response?.statusCode}',
      );
      throw ApiFailure(
        message: 'No se pudo cargar el detalle del partido. Comprueba tu conexión e inténtalo de nuevo.',
        errorType: error.type.name,
        statusCode: error.response?.statusCode,
      );
    } on ApiFailure catch (error) {
      debugPrint(
        'Error al cargar detalle del partido: tipo=${error.errorType}, '
        'statusCode=${error.statusCode}',
      );
      rethrow;
    } catch (error) {
      debugPrint(
        'Error al cargar detalle del partido: '
        'tipo=${error.runtimeType}, detalle=$error',
      );
      throw ApiFailure(
        message:
            'No se pudo cargar el detalle del partido. Inténtalo más tarde.',
        errorType: error.runtimeType.toString(),
      );
    }
  }
}
