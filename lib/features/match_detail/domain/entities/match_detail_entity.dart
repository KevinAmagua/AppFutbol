class MatchDetailEntity {
  const MatchDetailEntity({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    required this.status,
    required this.leagueName,
    required this.countryName,
    required this.localDateTime,
    this.homeGoals,
    this.awayGoals,
    this.matchday,
    this.venue,
  });

  final int id;
  final String homeTeam;
  final String awayTeam;
  final String status;
  final String leagueName;
  final String countryName;
  final DateTime localDateTime;
  final int? homeGoals;
  final int? awayGoals;
  final int? matchday;
  final String? venue;

  String get scoreOrVs {
    final hasNotStarted = status == 'SCHEDULED' || status == 'TIMED';
    if (hasNotStarted || homeGoals == null || awayGoals == null) {
      return 'vs';
    }
    return '$homeGoals - $awayGoals';
  }
}
