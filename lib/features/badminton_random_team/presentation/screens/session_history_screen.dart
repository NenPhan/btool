import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../application/session_providers.dart';
import '../../domain/models/player.dart';
import '../widgets/fairness_stats_panel.dart';
import '../widgets/session_shell_scaffold.dart';

/// Screen displaying all previous rounds and full participation history.
class SessionHistoryScreen extends ConsumerWidget {
  const SessionHistoryScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionByIdProvider(sessionId));
    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Không tìm thấy buổi đánh')),
        body: EmptyStateView(
          icon: Icons.search_off_rounded,
          title: 'Buổi đánh không tồn tại',
          subtitle: 'Vui lòng quay lại trang chủ.',
          action: FilledButton(
            onPressed: () => context.go('/'),
            child: const Text('Về trang chủ'),
          ),
        ),
      );
    }

    final isMobile = Breakpoints.of(context) == ScreenSize.mobile;
    final playersById = <String, Player>{
      for (final p in session.players) p.id: p,
    };
    final reversedRounds = session.rounds.reversed.toList();

    final roundsList = reversedRounds.isEmpty
        ? const EmptyStateView(
            icon: Icons.history_rounded,
            title: 'Chưa có lịch sử lượt đấu',
            subtitle: 'Các lượt chia đội sẽ xuất hiện tại đây sau khi tạo.',
          )
        : ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: reversedRounds.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final round = reversedRounds[index];
              return Card(
                child: ExpansionTile(
                  initiallyExpanded: index == 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: Text(
                    'Round #${round.roundNumber}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${round.teams.length} đội • '
                    '${DateFormatter.formatTime(round.createdAt)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: 'Xóa lượt này',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.error,
                    ),
                    onPressed: () async {
                      final ok = await showConfirmDialog(
                        context,
                        title: 'Xóa Round #${round.roundNumber}?',
                        message:
                            'Thống kê lượt ra sân của toàn buổi sẽ được tự động tính lại.',
                        confirmLabel: 'Xóa lượt',
                        isDestructive: true,
                      );
                      if (ok) {
                        await ref
                            .read(sessionListProvider.notifier)
                            .deleteRound(session.id, round.id);
                      }
                    },
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final team in round.teams)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                'Team ${team.teamNumber}: '
                                '${team.playerIds.map((id) => playersById[id]?.name ?? 'Unknown').join(', ')}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          if (round.restingPlayerIds.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                'Nghỉ: ${round.restingPlayerIds.map((id) => playersById[id]?.name ?? 'Unknown').join(', ')}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );

    return SessionShellScaffold(
      session: session,
      currentTabIndex: 2,
      body: SingleChildScrollView(
        child: CenteredContentContainer(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: ResponsiveBuilder(
            mobile: (_) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FairnessStatsPanel(session: session),
                const SizedBox(height: 16),
                roundsList,
              ],
            ),
            desktop: (_) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: roundsList),
                const SizedBox(width: 24),
                Expanded(flex: 4, child: FairnessStatsPanel(session: session)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
