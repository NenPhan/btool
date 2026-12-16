import 'package:btool/features/badminton_random_team/domain/models/player.dart';
import 'package:btool/features/badminton_random_team/domain/models/round.dart';
import 'package:btool/features/badminton_random_team/domain/models/session.dart';
import 'package:btool/features/badminton_random_team/domain/models/team.dart';
import 'package:btool/features/badminton_random_team/domain/services/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StatsCalculator', () {
    final now = DateTime(2027, 1, 1);
    final players = [
      Player(id: 'p1', name: 'An', joinedAt: now),
      Player(id: 'p2', name: 'Binh', joinedAt: now),
      Player(id: 'p3', name: 'Chi', isActive: false, joinedAt: now),
    ];

    final rounds = [
      Round(
        id: 'r1',
        roundNumber: 1,
        createdAt: now,
        teams: const [
          Team(id: 't1', teamNumber: 1, playerIds: ['p1', 'p3']),
        ],
        restingPlayerIds: const ['p2'],
      ),
      Round(
        id: 'r2',
        roundNumber: 2,
        createdAt: now,
        teams: const [
          Team(id: 't2', teamNumber: 1, playerIds: ['p1', 'p2']),
        ],
        restingPlayerIds: const [],
      ),
    ];

    test('computes appearance and resting counts accurately', () {
      final session = Session(
        id: 's1',
        name: 'Friday',
        date: now,
        createdAt: now,
        updatedAt: now,
        players: players,
        rounds: rounds,
      );

      final history = StatsCalculator.buildHistory(session);
      final byId = {for (final h in history) h.playerId: h};

      expect(byId['p1']!.appearanceCount, 2);
      expect(byId['p1']!.roundNumbersPlayed, [1, 2]);
      expect(byId['p2']!.appearanceCount, 1);
      expect(byId['p2']!.restingCount, 1);
      expect(byId['p3']!.appearanceCount, 1);
      expect(byId['p3']!.isActive, isFalse);

      final summary = StatsCalculator.summarizeFairness(session);
      expect(summary.minAppearances, 1);
      expect(summary.maxAppearances, 2);
      expect(summary.spread, 1);
      expect(summary.isBalanced, isTrue);
    });

    test('recalculates cleanly when a round is removed', () {
      final countsWithoutR1 =
          StatsCalculator.computeAppearanceCounts([rounds[1]]);
      expect(countsWithoutR1['p1'], 1);
      expect(countsWithoutR1['p2'], 1);
      expect(countsWithoutR1['p3'], isNull);
    });
  });
}
