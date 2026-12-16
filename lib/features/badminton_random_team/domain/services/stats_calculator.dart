import 'dart:math';

import '../models/player.dart';
import '../models/player_appearance_history.dart';
import '../models/round.dart';
import '../models/session.dart';

/// Pure functions to derive player appearance statistics from [Round] history.
///
/// Computing counts from [Session.rounds] guarantees zero desynchronization
/// when rounds are undone, regenerated, or deleted.
abstract final class StatsCalculator {
  /// Returns a map of `playerId -> appearanceCount` across [rounds].
  static Map<String, int> computeAppearanceCounts(List<Round> rounds) {
    final counts = <String, int>{};
    for (final round in rounds) {
      for (final team in round.teams) {
        for (final playerId in team.playerIds) {
          counts[playerId] = (counts[playerId] ?? 0) + 1;
        }
      }
    }
    return counts;
  }

  /// Builds detailed appearance history for all players in [session].
  static List<PlayerAppearanceHistory> buildHistory(Session session) {
    final playedRounds = <String, List<int>>{};
    final restingCounts = <String, int>{};

    for (final round in session.rounds) {
      for (final team in round.teams) {
        for (final playerId in team.playerIds) {
          playedRounds.putIfAbsent(playerId, () => []).add(round.roundNumber);
        }
      }
      for (final restingId in round.restingPlayerIds) {
        restingCounts[restingId] = (restingCounts[restingId] ?? 0) + 1;
      }
    }

    return session.players.map((Player player) {
      final roundsList = playedRounds[player.id] ?? const <int>[];
      return PlayerAppearanceHistory(
        playerId: player.id,
        playerName: player.name,
        isActive: player.isActive,
        appearanceCount: roundsList.length,
        restingCount: restingCounts[player.id] ?? 0,
        roundNumbersPlayed: roundsList,
      );
    }).toList(growable: false);
  }

  /// Summarizes fairness across currently active players in [session].
  static FairnessSummary summarizeFairness(Session session) {
    final active = session.activePlayers;
    if (active.isEmpty) {
      return FairnessSummary(
        minAppearances: 0,
        maxAppearances: 0,
        totalRounds: session.rounds.length,
      );
    }

    final counts = computeAppearanceCounts(session.rounds);
    var minVal = counts[active.first.id] ?? 0;
    var maxVal = minVal;

    for (final player in active.skip(1)) {
      final count = counts[player.id] ?? 0;
      minVal = min(minVal, count);
      maxVal = max(maxVal, count);
    }

    return FairnessSummary(
      minAppearances: minVal,
      maxAppearances: maxVal,
      totalRounds: session.rounds.length,
    );
  }
}
