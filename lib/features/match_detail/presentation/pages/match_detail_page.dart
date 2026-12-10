import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/match_detail_entity.dart';
import '../../domain/usecases/get_match_detail_usecase.dart';
import '../widgets/detail_info_row_widget.dart';

class MatchDetailPage extends StatefulWidget {
  const MatchDetailPage({
    super.key,
    required this.matchId,
    required this.getMatchDetailUseCase,
  });

  final int matchId;
  final GetMatchDetailUseCase getMatchDetailUseCase;

  @override
  State<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends State<MatchDetailPage> {
  late final Future<MatchDetailEntity> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = widget.getMatchDetailUseCase(widget.matchId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del partido')),
      body: FutureBuilder<MatchDetailEntity>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = error is ApiFailure
                ? error.message
                : 'No se pudo cargar el detalle del partido. Inténtalo más tarde.';
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(message, textAlign: TextAlign.center),
              ),
            );
          }

          final detail = snapshot.data;
          if (detail == null) {
            return const Center(
              child: Text('No se pudo cargar el detalle del partido.'),
            );
          }

          return _MatchDetailContent(detail: detail);
        },
      ),
    );
  }
}

class _MatchDetailContent extends StatelessWidget {
  const _MatchDetailContent({required this.detail});

  final MatchDetailEntity detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localDateTime = detail.localDateTime;
    final date =
        '${localDateTime.day.toString().padLeft(2, '0')}/'
        '${localDateTime.month.toString().padLeft(2, '0')}/'
        '${localDateTime.year.toString().padLeft(4, '0')}';
    final time =
        '${localDateTime.hour.toString().padLeft(2, '0')}:'
        '${localDateTime.minute.toString().padLeft(2, '0')}';
    final venue = detail.venue?.trim();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primary, const Color(0xFF1E7A50)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  detail.leagueName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onPrimary.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        detail.homeTeam,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Text(
                        detail.scoreOrVs,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        detail.awayTeam,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Column(
                children: [
                  DetailInfoRowWidget(label: 'Liga', value: detail.leagueName),
                  DetailInfoRowWidget(label: 'País', value: detail.countryName),
                  if (detail.matchday != null)
                    DetailInfoRowWidget(
                      label: 'Jornada',
                      value: detail.matchday.toString(),
                    ),
                  if (venue != null && venue.isNotEmpty)
                    DetailInfoRowWidget(label: 'Estadio', value: venue),
                  DetailInfoRowWidget(label: 'Fecha', value: date),
                  DetailInfoRowWidget(label: 'Hora local', value: time),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
