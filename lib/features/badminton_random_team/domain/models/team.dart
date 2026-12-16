/// A generated team within a [Round].
class Team {
  const Team({
    required this.id,
    required this.teamNumber,
    required this.playerIds,
  });

  final String id;
  final int teamNumber;
  final List<String> playerIds;

  Team copyWith({
    String? id,
    int? teamNumber,
    List<String>? playerIds,
  }) {
    return Team(
      id: id ?? this.id,
      teamNumber: teamNumber ?? this.teamNumber,
      playerIds: playerIds ?? this.playerIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'teamNumber': teamNumber,
        'playerIds': playerIds,
      };

  factory Team.fromJson(Map<String, dynamic> json) => Team(
        id: json['id'] as String,
        teamNumber: json['teamNumber'] as int,
        playerIds: List<String>.from(json['playerIds'] as List),
      );
}
