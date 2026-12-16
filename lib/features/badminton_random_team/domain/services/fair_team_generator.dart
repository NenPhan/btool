import 'dart:math';

import 'package:uuid/uuid.dart';

import '../models/generation_settings.dart';
import '../models/player.dart';
import '../models/round.dart';
import '../models/team.dart';

/// Thrown when there are not enough active players to form a team.
class InsufficientPlayersException implements Exception {
  InsufficientPlayersException(this.message);

  final String message;

  @override
  String toString() => 'InsufficientPlayersException: $message';
}

/// Generates fair random teams using Stratified Priority-Bucket Randomization.
///
/// Primary invariant: active players with fewer appearances are strictly
/// prioritized over players with more appearances, while players with equal
/// appearance counts have equal selection probability.
class FairTeamGenerator {
  FairTeamGenerator({Random? random, Uuid? uuid})
      : _random = random ?? Random.secure(),
        _uuid = uuid ?? const Uuid();

  final Random _random;
  final Uuid _uuid;

  Round generateRound({
    required List<Player> activePlayers,
    required Map<String, int> appearanceCounts,
    required GenerationSettings settings,
    required int nextRoundNumber,
    DateTime? timestamp,
  }) {
    final teamSize = settings.teamSize;
    if (teamSize < 2) {
      throw ArgumentError.value(teamSize, 'teamSize', 'Must be at least 2');
    }

    final totalPlayers = activePlayers.length;
    if (totalPlayers < teamSize &&
        !(settings.allowIncompleteTeam && totalPlayers >= 2)) {
      throw InsufficientPlayersException(
        'Cần ít nhất $teamSize người chơi đang hoạt động để chia đội.',
      );
    }

    final int totalSlots;
    if (settings.allowIncompleteTeam && (totalPlayers % teamSize >= 2)) {
      totalSlots = totalPlayers;
    } else {
      totalSlots = (totalPlayers ~/ teamSize) * teamSize;
    }

    // 1. Group active players into buckets by current appearance count.
    final buckets = <int, List<Player>>{};
    for (final player in activePlayers) {
      final count = appearanceCounts[player.id] ?? 0;
      buckets.putIfAbsent(count, () => []).add(player);
    }

    final sortedCounts = buckets.keys.toList()..sort();

    // 2. Select from lowest appearance bucket upward; shuffle inside each bucket
    //    so registration order has zero influence on selection probability.
    final selected = <Player>[];
    final resting = <Player>[];

    for (final count in sortedCounts) {
      final bucket = List<Player>.from(buckets[count]!);
      bucket.shuffle(_random);

      final remainingNeeded = totalSlots - selected.length;
      if (remainingNeeded <= 0) {
        resting.addAll(bucket);
      } else if (bucket.length <= remainingNeeded) {
        selected.addAll(bucket);
      } else {
        selected.addAll(bucket.take(remainingNeeded));
        resting.addAll(bucket.skip(remainingNeeded));
      }
    }

    // 3. Shuffle selected players before splitting into teams so lower-count
    //    players are not biased toward Team 1.
    selected.shuffle(_random);

    final teams = <Team>[];
    var teamIndex = 1;
    for (var i = 0; i < selected.length; i += teamSize) {
      final end = min(i + teamSize, selected.length);
      teams.add(
        Team(
          id: _uuid.v4(),
          teamNumber: teamIndex++,
          playerIds: selected.sublist(i, end).map((p) => p.id).toList(),
        ),
      );
    }

    return Round(
      id: _uuid.v4(),
      roundNumber: nextRoundNumber,
      createdAt: timestamp ?? DateTime.now(),
      teams: teams,
      restingPlayerIds: resting.map((p) => p.id).toList(),
    );
  }
}
