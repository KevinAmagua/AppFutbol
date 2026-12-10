import 'match_entity.dart';

class LeagueMatchesGroup {
  const LeagueMatchesGroup({required this.leagueName, required this.matches});

  final String leagueName;
  final List<MatchEntity> matches;
}
