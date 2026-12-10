import '../entities/match_detail_entity.dart';

abstract interface class MatchDetailRepository {
  Future<MatchDetailEntity> getMatchDetail(int matchId);
}
