import 'generation_settings.dart';
import 'player.dart';
import 'round.dart';

/// A badminton session containing players, settings, and generated rounds.
class Session {
  const Session({
    required this.id,
    required this.name,
    required this.date,
    this.description,
    required this.createdAt,
    required this.updatedAt,
    this.players = const [],
    this.settings = const GenerationSettings(),
    this.rounds = const [],
  });

  final String id;
  final String name;
  final DateTime date;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Player> players;
  final GenerationSettings settings;
  final List<Round> rounds;

  List<Player> get activePlayers =>
      players.where((p) => p.isActive).toList(growable: false);

  Round? get latestRound => rounds.isEmpty ? null : rounds.last;

  Session copyWith({
    String? id,
    String? name,
    DateTime? date,
    String? description,
    bool clearDescription = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Player>? players,
    GenerationSettings? settings,
    List<Round>? rounds,
  }) {
    return Session(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      description: clearDescription ? null : (description ?? this.description),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      players: players ?? this.players,
      settings: settings ?? this.settings,
      rounds: rounds ?? this.rounds,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'date': date.toIso8601String(),
        'description': description,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'players': players.map((p) => p.toJson()).toList(),
        'settings': settings.toJson(),
        'rounds': rounds.map((r) => r.toJson()).toList(),
      };

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        id: json['id'] as String,
        name: json['name'] as String,
        date: DateTime.parse(json['date'] as String),
        description: json['description'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        players: (json['players'] as List)
            .map((e) => Player.fromJson(e as Map<String, dynamic>))
            .toList(),
        settings: GenerationSettings.fromJson(
          json['settings'] as Map<String, dynamic>,
        ),
        rounds: (json['rounds'] as List)
            .map((e) => Round.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
