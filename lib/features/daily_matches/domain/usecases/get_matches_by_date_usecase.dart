import '../entities/league_matches_group.dart';
import '../entities/match_entity.dart';
import '../repositories/daily_matches_repository.dart';

class GetMatchesByDateUseCase {
  const GetMatchesByDateUseCase(this._repository);

  final DailyMatchesRepository _repository;

  Future<List<LeagueMatchesGroup>> call(DateTime date) async {
    final matches = await _repository.getMatchesByDate(date);
    final groupedMatches = <String, List<MatchEntity>>{};

    for (final match in matches) {
      groupedMatches.putIfAbsent(match.leagueName, () => []).add(match);
    }

    return groupedMatches.entries
        .map(
          (entry) => LeagueMatchesGroup(
            leagueName: entry.key,
            matches: List.unmodifiable(entry.value),
          ),
        )
        .toList(growable: false);
  }
}
