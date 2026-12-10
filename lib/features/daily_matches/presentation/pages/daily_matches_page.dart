import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../../match_detail/domain/usecases/get_match_detail_usecase.dart';
import '../../../match_detail/presentation/pages/match_detail_page.dart';
import '../../domain/entities/league_matches_group.dart';
import '../../domain/entities/match_entity.dart';
import '../../domain/usecases/get_matches_by_date_usecase.dart';
import '../widgets/league_section_widget.dart';

class DailyMatchesPage extends StatefulWidget {
  const DailyMatchesPage({
    super.key,
    required this.getMatchesByDateUseCase,
    required this.getMatchDetailUseCase,
  });

  final GetMatchesByDateUseCase getMatchesByDateUseCase;
  final GetMatchDetailUseCase getMatchDetailUseCase;

  @override
  State<DailyMatchesPage> createState() => _DailyMatchesPageState();
}

class _DailyMatchesPageState extends State<DailyMatchesPage> {
  late DateTime _selectedDate;
  late Future<List<LeagueMatchesGroup>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _matchesFuture = widget.getMatchesByDateUseCase(_selectedDate);
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate = today.subtract(const Duration(days: 30));
    final lastDate = today.add(const Duration(days: 30));
    final initialDate = _selectedDate.isBefore(firstDate)
        ? firstDate
        : _selectedDate.isAfter(lastDate)
        ? lastDate
        : _selectedDate;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (!mounted || pickedDate == null) {
      return;
    }

    final selectedDate = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
    );
    if (selectedDate == _selectedDate) {
      return;
    }

    setState(() {
      _selectedDate = selectedDate;
      _matchesFuture = widget.getMatchesByDateUseCase(_selectedDate);
    });
  }

  void _openMatchDetail(MatchEntity match) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (context) => MatchDetailPage(
          matchId: match.id,
          getMatchDetailUseCase: widget.getMatchDetailUseCase,
        ),
      ),
    );
  }

  String get _formattedSelectedDate {
    return '${_selectedDate.year.toString().padLeft(4, '0')}-'
        '${_selectedDate.month.toString().padLeft(2, '0')}-'
        '${_selectedDate.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Partidos'),
        actions: [
          IconButton(
            onPressed: _selectDate,
            tooltip: 'Seleccionar fecha',
            icon: const Icon(Icons.calendar_month_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.onPrimary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.sports_soccer_rounded,
                    color: colors.onPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fecha seleccionada',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formattedSelectedDate,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _selectDate,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onPrimary,
                    backgroundColor: colors.onPrimary.withValues(alpha: 0.14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.event, size: 18),
                  label: const Text('Cambiar'),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<LeagueMatchesGroup>>(
              future: _matchesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  final error = snapshot.error;
                  final errorMessage = error is ApiFailure
                      ? error.message
                      : 'No se pudieron cargar los partidos. Inténtalo de nuevo más tarde.';
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 44,
                            color: colors.error,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            errorMessage,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final groups = snapshot.data ?? const <LeagueMatchesGroup>[];
                if (groups.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sports_soccer_outlined,
                            size: 48,
                            color: colors.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No hay partidos programados en esta fecha',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                  itemCount: groups.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: colors.primary.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Text(
                              'Local  ·  Marcador  ·  Visitante',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    final group = groups[index - 1];
                    return LeagueSectionWidget(
                      group: group,
                      onMatchTap: _openMatchDetail,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
