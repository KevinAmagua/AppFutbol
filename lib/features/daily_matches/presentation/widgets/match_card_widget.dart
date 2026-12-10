import 'package:material_ui/material_ui.dart';

import '../../domain/entities/match_entity.dart';

class MatchCardWidget extends StatelessWidget {
  const MatchCardWidget({super.key, required this.match, required this.onTap});

  final MatchEntity match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localTime = match.localStartTime;
    final formattedTime =
        '${localTime.hour.toString().padLeft(2, '0')}:'
        '${localTime.minute.toString().padLeft(2, '0')}';
    final hasStarted = !(match.status == 'SCHEDULED' || match.status == 'TIMED') &&
        match.homeGoals != null &&
        match.awayGoals != null;
    final isLive = match.status == 'IN_PLAY' || match.status == 'PAUSED';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              SizedBox(
                width: 52,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formattedTime,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isLive ? 'EN VIVO' : (hasStarted ? 'FINAL' : 'PRÓX.'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isLive
                            ? const Color(0xFFC62828)
                            : colors.outline,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  match.homeTeam,
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: hasStarted
                      ? colors.primary.withValues(alpha: 0.10)
                      : const Color(0xFFF1F5F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: hasStarted
                        ? colors.primary.withValues(alpha: 0.20)
                        : colors.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
                child: Text(
                  match.scoreOrVs,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: hasStarted ? colors.primary : colors.onSurface,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  match.awayTeam,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.outline,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
