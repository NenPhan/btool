import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/registry/tool_registry.dart';
import '../../../core/responsive/breakpoints.dart';
import '../../../core/responsive/responsive_builder.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/theme_toggle_button.dart';
import '../../badminton_random_team/application/session_providers.dart';
import 'widgets/recent_session_tile.dart';
import 'widgets/tool_card.dart';

/// Home / Tools Directory screen for BTool.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(sessionListProvider);
    final screenSize = Breakpoints.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: CenteredContentContainer(
                padding: EdgeInsets.symmetric(
                  horizontal: screenSize == ScreenSize.mobile ? 20 : 36,
                  vertical: screenSize == ScreenSize.mobile ? 32 : 48,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.bolt_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'BTool',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                'One place. Many tools.',
                                style: TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const ThemeToggleButton(color: Colors.white),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Tổ chức buổi cầu lông nhanh gọn & công bằng',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontSize: screenSize == ScreenSize.mobile ? 23 : 28,
                          ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Chia đội ngẫu nhiên ưu tiên người ít lượt ra sân, theo dõi lịch sử và thống kê ngay trên trình duyệt.',
                      style: TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () => context.go('/badminton/session/new'),
                      icon: const Icon(Icons.add_rounded, size: 22),
                      label: const Text('Tạo buổi đánh mới'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: CenteredContentContainer(
              padding: EdgeInsets.symmetric(
                horizontal: screenSize == ScreenSize.mobile ? 16 : 32,
                vertical: 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sessionsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: LinearProgressIndicator(),
                    ),
                    error: (err, _) => Card(
                      color: AppColors.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: AppColors.error),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Không thể tải danh sách buổi đánh: $err',
                                style: const TextStyle(color: AppColors.error),
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  ref.invalidate(sessionListProvider),
                              child: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    data: (sessions) {
                      if (sessions.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Buổi đánh gần đây',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 14),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final cols =
                                  screenSize == ScreenSize.mobile ? 1 : 2;
                              const spacing = 14.0;
                              final itemWidth =
                                  (constraints.maxWidth - (cols - 1) * spacing) /
                                      cols;

                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: [
                                  for (final session in sessions)
                                    SizedBox(
                                      width: itemWidth,
                                      child: RecentSessionTile(
                                        session: session,
                                        onTap: () => context.go(
                                          '/badminton/session/${session.id}',
                                        ),
                                        onDelete: () async {
                                          final ok = await showConfirmDialog(
                                            context,
                                            title: 'Xóa buổi đánh?',
                                            message:
                                                'Buổi "${session.name}" và toàn bộ lịch sử các lượt sẽ bị xóa vĩnh viễn.',
                                            confirmLabel: 'Xóa',
                                            isDestructive: true,
                                          );
                                          if (ok) {
                                            await ref
                                                .read(
                                                    sessionListProvider.notifier)
                                                .deleteSession(session.id);
                                          }
                                        },
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 32),
                        ],
                      );
                    },
                  ),
                  Text(
                    'Badminton Tools',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = switch (screenSize) {
                        ScreenSize.desktop => 3,
                        ScreenSize.tablet => 2,
                        ScreenSize.mobile => 1,
                      };
                      const spacing = 16.0;
                      final itemWidth =
                          (constraints.maxWidth - (crossAxisCount - 1) * spacing) /
                              crossAxisCount;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final tool in ToolRegistry.tools)
                            SizedBox(
                              width: itemWidth,
                              child: ToolCard(
                                tool: tool,
                                onTap: () => context.go(tool.route),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
