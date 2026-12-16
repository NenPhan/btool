/// Configuration for how teams are generated in a session.
class GenerationSettings {
  const GenerationSettings({
    this.teamSize = 4,
    this.allowIncompleteTeam = false,
  });

  final int teamSize;
  final bool allowIncompleteTeam;

  GenerationSettings copyWith({
    int? teamSize,
    bool? allowIncompleteTeam,
  }) {
    return GenerationSettings(
      teamSize: teamSize ?? this.teamSize,
      allowIncompleteTeam: allowIncompleteTeam ?? this.allowIncompleteTeam,
    );
  }

  Map<String, dynamic> toJson() => {
        'teamSize': teamSize,
        'allowIncompleteTeam': allowIncompleteTeam,
      };

  factory GenerationSettings.fromJson(Map<String, dynamic> json) =>
      GenerationSettings(
        teamSize: (json['teamSize'] as int?) ?? 4,
        allowIncompleteTeam: (json['allowIncompleteTeam'] as bool?) ?? false,
      );
}
