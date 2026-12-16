/// Derived appearance statistics for a single player in a session.
class PlayerAppearanceHistory {
  const PlayerAppearanceHistory({
    required this.playerId,
    required this.playerName,
    required this.isActive,
    required this.appearanceCount,
    required this.restingCount,
    required this.roundNumbersPlayed,
  });

  final String playerId;
  final String playerName;
  final bool isActive;
  final int appearanceCount;
  final int restingCount;
  final List<int> roundNumbersPlayed;
}

/// Summary of fairness across active players in a session.
class FairnessSummary {
  const FairnessSummary({
    required this.minAppearances,
    required this.maxAppearances,
    required this.totalRounds,
  });

  final int minAppearances;
  final int maxAppearances;
  final int totalRounds;

  int get spread => maxAppearances - minAppearances;
  bool get isBalanced => spread <= 1;
}
