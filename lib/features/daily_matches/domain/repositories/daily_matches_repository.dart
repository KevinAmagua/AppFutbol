import '../entities/match_entity.dart';

abstract interface class DailyMatchesRepository {
  Future<List<MatchEntity>> getMatchesByDate(DateTime date);
}
