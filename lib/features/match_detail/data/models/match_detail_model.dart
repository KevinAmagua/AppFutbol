import '../../domain/entities/match_detail_entity.dart';

class MatchDetailModel extends MatchDetailEntity {
  const MatchDetailModel({
    required super.id,
    required super.homeTeam,
    required super.awayTeam,
    required super.status,
    required super.leagueName,
    required super.countryName,
    required super.localDateTime,
    super.homeGoals,
    super.awayGoals,
    super.matchday,
    super.venue,
  });

  factory MatchDetailModel.fromJson(Map<String, dynamic> json) {
    final competition = json['competition'] as Map<String, dynamic>? ?? {};
    final area = json['area'] as Map<String, dynamic>? ?? {};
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

    return MatchDetailModel(
      id: id,
      homeTeam: homeTeam['name'] as String? ?? 'Equipo local',
      awayTeam: awayTeam['name'] as String? ?? 'Equipo visitante',
      status: json['status'] as String? ?? '',
      leagueName: competition['name'] as String? ?? 'Liga desconocida',
      countryName: area['name'] as String? ?? 'País desconocido',
      localDateTime: DateTime.parse(utcDate).toLocal(),
      homeGoals: (fullTime['home'] as num?)?.toInt(),
      awayGoals: (fullTime['away'] as num?)?.toInt(),
      matchday: (json['matchday'] as num?)?.toInt(),
      venue: json['venue'] as String?,
    );
  }
}
