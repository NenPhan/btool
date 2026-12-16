import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../application/session_providers.dart';
import '../../domain/models/session.dart';
import '../../domain/services/fair_team_generator.dart';
import '../../domain/services/stats_calculator.dart';
import '../widgets/bulk_paste_dialog.dart';
import '../widgets/player_list_tile.dart';
import '../widgets/quick_add_player_bar.dart';
import '../widgets/session_shell_scaffold.dart';
import '../widgets/team_size_selector.dart';

/// Screen for managing players and configuring team generation settings.
class TeamConfigScreen extends ConsumerWidget {
  const TeamConfigScreen({super.key, required this.sessionId});

  final String sessionId;

  Future<void> _handleBulkPaste(BuildContext context, WidgetRef ref) async {
    final result = await showBulkPasteDialog(context);
    if (result == null) return;
    final added = await ref.read(sessionListProvider.notifier).addPlayersBulk(
          sessionId,
          result.names,
          autoSuffixDuplicates: result.autoSuffixDuplicates,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã thêm $added người chơi.')),
      );
    }
  }

  Future<void> _handleGenerate(
    BuildContext context,
    WidgetRef ref,
    Session session,
  ) async {
    try {
      await ref.read(sessionListProvider.notifier).generateNextRound(session.id);
      if (context.mounted) {
        context.go('/badminton/session/${session.id}/results');
      }
    } on InsufficientPlayersException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.error,
            content: Text(e.message),
          ),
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
          subtitle: 'Có thể buổi đánh đã bị xóa hoặc đường dẫn không hợp lệ.',
          action: FilledButton(
            onPressed: () => context.go('/'),
            child: const Text('Về trang chủ'),
          ),
        ),
      );
    }

    final counts = StatsCalculator.computeAppearanceCounts(session.rounds);
    final activeCount = session.activePlayers.length;
    final teamSize = session.settings.teamSize;
    final canGenerate = activeCount >= teamSize ||
        (session.settings.allowIncompleteTeam && activeCount >= 2);

    final generateButton = SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton.icon(
        onPressed:
            canGenerate ? () => _handleGenerate(context, ref, session) : null,
        icon: const Icon(Icons.shuffle_rounded, size: 22),
        label: Text(
          session.rounds.isEmpty
              ? 'Generate Teams (Lượt 1)'
              : 'Generate Next Round (Lượt ${session.rounds.length + 1})',
        ),
      ),
    );

    final playersSection = Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Danh sách người chơi',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$activeCount/${session.players.length} đang chơi',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            QuickAddPlayerBar(
              onAddSingle: (name) => ref
                  .read(sessionListProvider.notifier)
                  .addPlayer(session.id, name),
              onBulkPaste: () => _handleBulkPaste(context, ref),
            ),
            const SizedBox(height: 16),
            if (session.players.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: EmptyStateView(
                  icon: Icons.group_add_rounded,
                  title: 'Chưa có người chơi',
                  subtitle:
                      'Nhập từng tên ở trên hoặc bấm "Dán" để nhập nhanh cả danh sách.',
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: session.players.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final player = session.players[index];
                  final appearances = counts[player.id] ?? 0;
                  return PlayerListTile(
                    player: player,
                    appearanceCount: appearances,
                    onToggleActive: () => ref
                        .read(sessionListProvider.notifier)
                        .togglePlayerActive(session.id, player.id),
                    onRename: (newName) => ref
                        .read(sessionListProvider.notifier)
                        .renamePlayer(session.id, player.id, newName),
                    onDelete: () async {
                      if (appearances > 0) {
                        final ok = await showConfirmDialog(
                          context,
                          title: 'Xóa người chơi?',
                          message:
                              '${player.name} đã tham gia $appearances lượt. '
                              'Bạn nên dùng nút Tạm nghỉ để giữ lịch sử, hoặc xác nhận xóa.',
                          confirmLabel: 'Vẫn xóa',
                          isDestructive: true,
                        );
                        if (!ok) return;
                      }
                      await ref
                          .read(sessionListProvider.notifier)
                          .removePlayer(session.id, player.id);
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );

    final configSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TeamSizeSelector(
          settings: session.settings,
          activePlayerCount: activeCount,
          onChanged: (updated) => ref
              .read(sessionListProvider.notifier)
              .updateSettings(session.id, updated),
        ),
        if (!canGenerate && activeCount > 0) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Cần thêm ít nhất ${teamSize - activeCount} người chơi '
                    'hoặc giảm số người mỗi đội.',
                    style: const TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (Breakpoints.of(context) != ScreenSize.mobile) generateButton,
      ],
    );

    final isMobile = Breakpoints.of(context) == ScreenSize.mobile;

    return SessionShellScaffold(
      session: session,
      currentTabIndex: 0,
      bottomBar: isMobile
          ? Container(
              color: Theme.of(context).colorScheme.surface,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: generateButton,
            )
          : null,
      body: SingleChildScrollView(
        child: CenteredContentContainer(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: ResponsiveBuilder(
            mobile: (_) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                configSection,
                const SizedBox(height: 16),
                playersSection,
              ],
            ),
            desktop: (_) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: playersSection),
                const SizedBox(width: 24),
                Expanded(flex: 4, child: configSection),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
