import '../entities/match_detail_entity.dart';
import '../repositories/match_detail_repository.dart';

class GetMatchDetailUseCase {
  const GetMatchDetailUseCase(this._repository);

  final MatchDetailRepository _repository;

  Future<MatchDetailEntity> call(int matchId) {
    return _repository.getMatchDetail(matchId);
  }
}
