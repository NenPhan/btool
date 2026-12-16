import 'package:flutter/material.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../badminton_random_team/domain/models/session.dart';

/// List tile for a previously saved badminton session.
class RecentSessionTile extends StatelessWidget {
  const RecentSessionTile({
    super.key,
    required this.session,
    required this.onTap,
    required this.onDelete,
  });

  final Session session;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.sports_tennis_rounded,
            color: colors.primary,
            size: 26,
          ),
        ),
        title: Text(
          session.name,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: colors.onSurface,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${DateFormatter.formatDate(session.date)} • '
            '${session.activePlayers.length} người • '
            '${session.rounds.length} lượt',
            style: TextStyle(
              fontSize: 14,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Xóa buổi đánh',
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: colors.onSurfaceVariant,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
