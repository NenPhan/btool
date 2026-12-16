import 'package:go_router/go_router.dart';

import '../../features/badminton_random_team/presentation/screens/session_create_screen.dart';
import '../../features/badminton_random_team/presentation/screens/session_history_screen.dart';
import '../../features/badminton_random_team/presentation/screens/team_config_screen.dart';
import '../../features/badminton_random_team/presentation/screens/team_results_screen.dart';
import '../../features/home/presentation/home_screen.dart';

/// Creates a declarative [GoRouter] instance for BTool Web.
GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/badminton/session/new',
        builder: (context, state) => const SessionCreateScreen(),
      ),
      GoRoute(
        path: '/badminton/session/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return TeamConfigScreen(sessionId: id);
        },
      ),
      GoRoute(
        path: '/badminton/session/:id/results',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return TeamResultsScreen(sessionId: id);
        },
      ),
      GoRoute(
        path: '/badminton/session/:id/history',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return SessionHistoryScreen(sessionId: id);
        },
      ),
    ],
  );
}
