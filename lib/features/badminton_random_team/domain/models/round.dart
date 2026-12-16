import 'team.dart';

/// A single round of randomly distributed teams and resting players.
class Round {
  const Round({
    required this.id,
    required this.roundNumber,
    required this.createdAt,
    required this.teams,
    this.restingPlayerIds = const [],
  });

  final String id;
  final int roundNumber;
  final DateTime createdAt;
  final List<Team> teams;
  final List<String> restingPlayerIds;

  Round copyWith({
    String? id,
    int? roundNumber,
    DateTime? createdAt,
    List<Team>? teams,
    List<String>? restingPlayerIds,
  }) {
    return Round(
      id: id ?? this.id,
      roundNumber: roundNumber ?? this.roundNumber,
      createdAt: createdAt ?? this.createdAt,
      teams: teams ?? this.teams,
      restingPlayerIds: restingPlayerIds ?? this.restingPlayerIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'roundNumber': roundNumber,
        'createdAt': createdAt.toIso8601String(),
        'teams': teams.map((t) => t.toJson()).toList(),
        'restingPlayerIds': restingPlayerIds,
      };

  factory Round.fromJson(Map<String, dynamic> json) => Round(
        id: json['id'] as String,
        roundNumber: json['roundNumber'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
        teams: (json['teams'] as List)
            .map((e) => Team.fromJson(e as Map<String, dynamic>))
            .toList(),
        restingPlayerIds:
            List<String>.from((json['restingPlayerIds'] as List?) ?? const []),
      );
}
