import 'package:flutter/material.dart';

import '../../domain/models/player.dart';
import '../../domain/models/team.dart';

/// Card displaying a single generated team and each member's appearance count.
class TeamResultCard extends StatelessWidget {
  const TeamResultCard({
    super.key,
    required this.team,
    required this.playersById,
    required this.appearanceCounts,
  });

  final Team team;
  final Map<String, Player> playersById;
  final Map<String, int> appearanceCounts;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Team ${team.teamNumber}',
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${team.playerIds.length} người',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Divider(height: 1, color: colors.outlineVariant),
            const SizedBox(height: 12),
            for (var i = 0; i < team.playerIds.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _MemberRow(
                name: playersById[team.playerIds[i]]?.name ?? 'Unknown',
                appearances: appearanceCounts[team.playerIds[i]] ?? 0,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.name,
    required this.appearances,
  });

  final String name;
  final int appearances;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(
          Icons.person_rounded,
          size: 20,
          color: colors.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            name,
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$appearances lượt',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: colors.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
