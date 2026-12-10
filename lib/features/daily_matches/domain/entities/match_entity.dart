class MatchEntity {
  const MatchEntity({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    required this.leagueName,
    required this.localStartTime,
    required this.status,
    this.homeGoals,
    this.awayGoals,
  });

  final int id;
  final String homeTeam;
  final String awayTeam;
  final String leagueName;
  final DateTime localStartTime;
  final String status;
  final int? homeGoals;
  final int? awayGoals;

  String get scoreOrVs {
    final hasNotStarted = status == 'SCHEDULED' || status == 'TIMED';
    if (hasNotStarted || homeGoals == null || awayGoals == null) {
      return 'vs';
    }
    return '$homeGoals - $awayGoals';
  }
}
