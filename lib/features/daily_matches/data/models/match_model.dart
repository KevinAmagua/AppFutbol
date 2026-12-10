import '../../domain/entities/match_entity.dart';

class MatchModel extends MatchEntity {
  const MatchModel({
    required super.id,
    required super.homeTeam,
    required super.awayTeam,
    required super.leagueName,
    required super.localStartTime,
    required super.status,
    super.homeGoals,
    super.awayGoals,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final competition = json['competition'] as Map<String, dynamic>? ?? {};
    final homeTeam = json['homeTeam'] as Map<String, dynamic>? ?? {};
    final awayTeam = json['awayTeam'] as Map<String, dynamic>? ?? {};
    final score = json['score'] as Map<String, dynamic>? ?? {};
    final fullTime = score['fullTime'] as Map<String, dynamic>? ?? {};
    final utcDate = json['utcDate'] as String?;
    final id = (json['id'] as num?)?.toInt();

    if (utcDate == null) {
      throw const FormatException('El partido no incluye utcDate.');
    }
    if (id == null) {
      throw const FormatException('El partido no incluye un id válido.');
    }

    return MatchModel(
      id: id,
      homeTeam: homeTeam['name'] as String? ?? 'Equipo local',
      awayTeam: awayTeam['name'] as String? ?? 'Equipo visitante',
      leagueName: competition['name'] as String? ?? 'Liga desconocida',
      localStartTime: DateTime.parse(utcDate).toLocal(),
      status: json['status'] as String? ?? '',
      homeGoals: (fullTime['home'] as num?)?.toInt(),
      awayGoals: (fullTime['away'] as num?)?.toInt(),
    );
  }
}
