import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/theme_toggle_button.dart';
import '../../domain/models/session.dart';

/// Shared responsive shell for session screens (Config, Results, History).
class SessionShellScaffold extends StatelessWidget {
  const SessionShellScaffold({
    super.key,
    required this.session,
    required this.currentTabIndex,
    required this.body,
    this.bottomBar,
    this.actions,
  });

  final Session session;
  final int currentTabIndex;
  final Widget body;
  final Widget? bottomBar;
  final List<Widget>? actions;

  void _onNavigate(BuildContext context, int index) {
    final id = session.id;
    switch (index) {
      case 0:
        context.go('/badminton/session/$id');
      case 1:
        context.go('/badminton/session/$id/results');
      case 2:
        context.go('/badminton/session/$id/history');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = Breakpoints.of(context);
    final isMobile = screenSize == ScreenSize.mobile;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Trang chủ BTool',
          icon: const Icon(Icons.home_rounded),
          onPressed: () => context.go('/'),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              session.name,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 19,
              ),
            ),
            Text(
              '${DateFormatter.formatDate(session.date)} • '
              '${session.activePlayers.length} người • '
              '${session.rounds.length} lượt',
              style: TextStyle(
                fontSize: 13.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          ...?actions,
          const ThemeToggleButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: isMobile
          ? body
          : Row(
              children: [
                NavigationRail(
                  selectedIndex: currentTabIndex,
                  onDestinationSelected: (i) => _onNavigate(context, i),
                  extended: screenSize == ScreenSize.desktop,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.tune_rounded),
                      label: Text('Cấu hình & Người chơi'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.groups_rounded),
                      label: Text('Kết quả chia đội'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.history_rounded),
                      label: Text('Lịch sử & Thống kê'),
                    ),
                  ],
                ),
                VerticalDivider(
                  width: 1,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                Expanded(child: body),
              ],
            ),
      bottomNavigationBar: isMobile
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ?bottomBar,
                NavigationBar(
                  selectedIndex: currentTabIndex,
                  onDestinationSelected: (i) => _onNavigate(context, i),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.tune_rounded),
                      label: 'Cấu hình',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.groups_rounded),
                      label: 'Kết quả',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.history_rounded),
                      label: 'Lịch sử',
                    ),
                  ],
                ),
              ],
            )
          : bottomBar,
    );
  }
}
