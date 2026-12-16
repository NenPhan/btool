import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/clipboard_helper.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../application/session_providers.dart';
import '../../domain/models/player.dart';
import '../../domain/models/round.dart';
import '../../domain/models/session.dart';
import '../../domain/services/fair_team_generator.dart';
import '../../domain/services/stats_calculator.dart';
import '../widgets/fairness_stats_panel.dart';
import '../widgets/session_shell_scaffold.dart';
import '../widgets/team_result_card.dart';

/// Screen displaying the latest generated round, teams, and fairness statistics.
class TeamResultsScreen extends ConsumerWidget {
  const TeamResultsScreen({super.key, required this.sessionId});

  final String sessionId;

  String _formatRoundForShare(
    Session session,
    Round round,
    Map<String, Player> playersById,
  ) {
    final buffer = StringBuffer()
      ..writeln('🏸 ${session.name} (${DateFormatter.formatDate(session.date)})')
      ..writeln('🎯 Lượt ${round.roundNumber}');

    for (final team in round.teams) {
      final names = team.playerIds
          .map((id) => playersById[id]?.name ?? 'Unknown')
          .join(', ');
      buffer.writeln('• Team ${team.teamNumber}: $names');
    }

    if (round.restingPlayerIds.isNotEmpty) {
      final restingNames = round.restingPlayerIds
          .map((id) => playersById[id]?.name ?? 'Unknown')
          .join(', ');
      buffer.writeln('⏸️ Nghỉ lượt này: $restingNames');
    }
    return buffer.toString().trim();
  }

  Future<void> _copyResults(
    BuildContext context,
    Session session,
    Round round,
    Map<String, Player> playersById,
  ) async {
    final text = _formatRoundForShare(session, round, playersById);
    await ClipboardHelper.copyText(text);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã sao chép kết quả chia đội!')),
      );
    }
  }

  Future<void> _generateNext(
    BuildContext context,
    WidgetRef ref,
    Session session,
  ) async {
    try {
      await ref.read(sessionListProvider.notifier).generateNextRound(session.id);
    } on InsufficientPlayersException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppColors.error, content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _regenerateLatest(
    BuildContext context,
    WidgetRef ref,
    Session session,
  ) async {
    try {
      await ref
          .read(sessionListProvider.notifier)
          .regenerateLatestRound(session.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã chia lại lượt hiện tại.')),
        );
      }
    } on InsufficientPlayersException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppColors.error, content: Text(e.message)),
        );
      }
    }
  }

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

    final latestRound = session.latestRound;
    final isMobile = Breakpoints.of(context) == ScreenSize.mobile;
    final playersById = {for (final p in session.players) p.id: p};
    final counts = StatsCalculator.computeAppearanceCounts(session.rounds);

    if (latestRound == null) {
      return SessionShellScaffold(
        session: session,
        currentTabIndex: 1,
        body: EmptyStateView(
          icon: Icons.groups_rounded,
          title: 'Chưa có lượt chia đội nào',
          subtitle: 'Hãy thêm người chơi và bấm Generate Teams để bắt đầu.',
          action: FilledButton.icon(
            onPressed: () => context.go('/badminton/session/${session.id}'),
            icon: const Icon(Icons.tune_rounded),
            label: const Text('Đi tới Cấu hình'),
          ),
        ),
      );
    }

    final nextRoundButton = SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton.icon(
        onPressed: () => _generateNext(context, ref, session),
        icon: const Icon(Icons.bolt_rounded, size: 22),
        label: Text('Generate Next Round (Lượt ${latestRound.roundNumber + 1})'),
      ),
    );

    return SessionShellScaffold(
      session: session,
      currentTabIndex: 1,
      actions: [
        IconButton(
          tooltip: 'Sao chép kết quả',
          icon: const Icon(Icons.copy_rounded),
          onPressed: () => _copyResults(context, session, latestRound, playersById),
        ),
        IconButton(
          tooltip: 'Chia lại lượt này',
          icon: const Icon(Icons.refresh_rounded),
          onPressed: () => _regenerateLatest(context, ref, session),
        ),
        IconButton(
          tooltip: 'Hoàn tác lượt này (Undo)',
          icon: const Icon(Icons.undo_rounded),
          onPressed: () async {
            final ok = await showConfirmDialog(
              context,
              title: 'Hoàn tác Lượt ${latestRound.roundNumber}?',
              message:
                  'Lượt vừa tạo sẽ bị xóa và thống kê ra sân được khôi phục về lượt trước.',
              confirmLabel: 'Hoàn tác',
              isDestructive: true,
            );
            if (ok) {
              await ref
                  .read(sessionListProvider.notifier)
                  .undoLatestRound(session.id);
            }
          },
        ),
      ],
      bottomBar: isMobile
          ? Container(
              color: Theme.of(context).colorScheme.surface,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: nextRoundButton,
            )
          : null,
      body: SingleChildScrollView(
        child: CenteredContentContainer(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Round #${latestRound.roundNumber}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Tạo lúc ${DateFormatter.formatTime(latestRound.createdAt)}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  if (!isMobile)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _copyResults(
                            context,
                            session,
                            latestRound,
                            playersById,
                          ),
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: const Text('Copy kết quả'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _regenerateLatest(context, ref, session),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Chia lại'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: () => _generateNext(context, ref, session),
                          icon: const Icon(Icons.bolt_rounded, size: 18),
                          label: Text('Lượt ${latestRound.roundNumber + 1}'),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final size = Breakpoints.fromWidth(constraints.maxWidth);
                  final cols = switch (size) {
                    ScreenSize.desktop => 3,
                    ScreenSize.tablet => 2,
                    ScreenSize.mobile => 1,
                  };
                  const spacing = 14.0;
                  final cardWidth =
                      (constraints.maxWidth - (cols - 1) * spacing) / cols;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final team in latestRound.teams)
                        SizedBox(
                          width: cardWidth,
                          child: TeamResultCard(
                            team: team,
                            playersById: playersById,
                            appearanceCounts: counts,
                          ),
                        ),
                    ],
                  );
                },
              ),
              if (latestRound.restingPlayerIds.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.airline_seat_recline_normal_rounded,
                          color: Theme.of(context)
                              .colorScheme
                              .onTertiaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nghỉ lượt này (ưu tiên tuyệt đối ở lượt sau)',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onTertiaryContainer,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                latestRound.restingPlayerIds
                                    .map((id) => playersById[id]?.name ?? 'Unknown')
                                    .join(', '),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onTertiaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FairnessStatsPanel(session: session),
            ],
          ),
        ),
      ),
    );
  }
}
