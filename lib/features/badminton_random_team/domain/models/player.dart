/// A player participating in a badminton session.
class Player {
  const Player({
    required this.id,
    required this.name,
    this.isActive = true,
    required this.joinedAt,
  });

  final String id;
  final String name;
  final bool isActive;
  final DateTime joinedAt;

  Player copyWith({
    String? id,
    String? name,
    bool? isActive,
    DateTime? joinedAt,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isActive': isActive,
        'joinedAt': joinedAt.toIso8601String(),
      };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        id: json['id'] as String,
        name: json['name'] as String,
        isActive: (json['isActive'] as bool?) ?? true,
        joinedAt: DateTime.parse(json['joinedAt'] as String),
      );
}
