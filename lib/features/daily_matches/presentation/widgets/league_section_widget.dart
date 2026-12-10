import 'package:material_ui/material_ui.dart';

import '../../domain/entities/league_matches_group.dart';
import '../../domain/entities/match_entity.dart';
import 'match_card_widget.dart';

class LeagueSectionWidget extends StatelessWidget {
  const LeagueSectionWidget({
    super.key,
    required this.group,
    required this.onMatchTap,
  });

  final LeagueMatchesGroup group;
  final ValueChanged<MatchEntity> onMatchTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    group.leagueName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2D25),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${group.matches.length}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...group.matches.map(
            (match) => MatchCardWidget(
              match: match,
              onTap: () => onMatchTap(match),
            ),
          ),
        ],
      ),
    );
  }
}
