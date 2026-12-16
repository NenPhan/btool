import 'dart:math';

import 'package:btool/features/badminton_random_team/domain/models/generation_settings.dart';
import 'package:btool/features/badminton_random_team/domain/models/player.dart';
import 'package:btool/features/badminton_random_team/domain/models/round.dart';
import 'package:btool/features/badminton_random_team/domain/services/fair_team_generator.dart';
import 'package:btool/features/badminton_random_team/domain/services/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

List<Player> _makePlayers(int count) {
  final now = DateTime(2027, 1, 1);
  return List.generate(
    count,
    (i) => Player(id: 'p$i', name: 'Player $i', joinedAt: now),
  );
}

void main() {
  group('FairTeamGenerator', () {
    test('maintains spread <= 1 over 30 consecutive rounds with 10 players', () {
      final players = _makePlayers(10);
      final generator = FairTeamGenerator(random: Random(42));
      const settings = GenerationSettings(teamSize: 4);
      final rounds = <Round>[];

      for (var r = 1; r <= 30; r++) {
        final counts = StatsCalculator.computeAppearanceCounts(rounds);
        final round = generator.generateRound(
          activePlayers: players,
          appearanceCounts: counts,
          settings: settings,
          nextRoundNumber: r,
        );
        rounds.add(round);

        expect(round.teams.length, 2);
        expect(round.restingPlayerIds.length, 2);

        final updatedCounts = StatsCalculator.computeAppearanceCounts(rounds);
        final values = players.map((p) => updatedCounts[p.id] ?? 0).toList();
        final spread = values.reduce(max) - values.reduce(min);
        expect(spread, lessThanOrEqualTo(1), reason: 'Failed at round $r');
      }
    });

    test('prioritizes resting players in the immediately following round', () {
      final players = _makePlayers(5);
      final generator = FairTeamGenerator(random: Random(7));
      const settings = GenerationSettings(teamSize: 4);

      final round1 = generator.generateRound(
        activePlayers: players,
        appearanceCounts: const {},
        settings: settings,
        nextRoundNumber: 1,
      );

      expect(round1.restingPlayerIds.length, 1);
      final restingInRound1 = round1.restingPlayerIds.first;

      final countsAfterR1 = StatsCalculator.computeAppearanceCounts([round1]);
      final round2 = generator.generateRound(
        activePlayers: players,
        appearanceCounts: countsAfterR1,
        settings: settings,
        nextRoundNumber: 2,
      );

      final round2Players = round2.teams.expand((t) => t.playerIds).toSet();
      expect(round2Players.contains(restingInRound1), isTrue);
    });

    test('has no registration-order bias when all counts are equal', () {
      final players = _makePlayers(6);
      const settings = GenerationSettings(teamSize: 4);
      var firstPlayerPicked = 0;
      var lastPlayerPicked = 0;
      const trials = 600;

      for (var i = 0; i < trials; i++) {
        final generator = FairTeamGenerator(random: Random(i));
        final round = generator.generateRound(
          activePlayers: players,
          appearanceCounts: const {},
          settings: settings,
          nextRoundNumber: 1,
        );
        final picked = round.teams.expand((t) => t.playerIds).toSet();
        if (picked.contains('p0')) firstPlayerPicked++;
        if (picked.contains('p5')) lastPlayerPicked++;
      }

      // Expected probability is 4/6 (~400/600). Allow wide statistical margin.
      expect(firstPlayerPicked, inInclusiveRange(330, 470));
      expect(lastPlayerPicked, inInclusiveRange(330, 470));
    });

    test('throws InsufficientPlayersException when active < teamSize', () {
      final players = _makePlayers(3);
      final generator = FairTeamGenerator(random: Random(1));
      const settings = GenerationSettings(teamSize: 4);

      expect(
        () => generator.generateRound(
          activePlayers: players,
          appearanceCounts: const {},
          settings: settings,
          nextRoundNumber: 1,
        ),
        throwsA(isA<InsufficientPlayersException>()),
      );
    });

    test('allows incomplete team when allowIncompleteTeam is enabled', () {
      final players = _makePlayers(10);
      final generator = FairTeamGenerator(random: Random(9));
      const settings = GenerationSettings(
        teamSize: 4,
        allowIncompleteTeam: true,
      );

      final round = generator.generateRound(
        activePlayers: players,
        appearanceCounts: const {},
        settings: settings,
        nextRoundNumber: 1,
      );

      expect(round.teams.length, 3);
      expect(round.teams[0].playerIds.length, 4);
      expect(round.teams[1].playerIds.length, 4);
      expect(round.teams[2].playerIds.length, 2);
      expect(round.restingPlayerIds, isEmpty);
    });
  });
}
