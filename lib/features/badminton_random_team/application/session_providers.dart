import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/storage/key_value_storage.dart';
import '../data/local_session_repository.dart';
import '../domain/models/generation_settings.dart';
import '../domain/models/player.dart';
import '../domain/models/round.dart';
import '../domain/models/session.dart';
import '../domain/repositories/session_repository.dart';
import '../domain/services/fair_team_generator.dart';
import '../domain/services/stats_calculator.dart';

final keyValueStorageProvider = Provider<KeyValueStorage>((ref) {
  throw UnimplementedError(
    'keyValueStorageProvider must be overridden in ProviderScope',
  );
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return LocalSessionRepository(ref.watch(keyValueStorageProvider));
});

final fairTeamGeneratorProvider = Provider<FairTeamGenerator>((ref) {
  return FairTeamGenerator();
});

final sessionListProvider =
    AsyncNotifierProvider<SessionListNotifier, List<Session>>(
  SessionListNotifier.new,
);

/// Watches a single [Session] by ID from [sessionListProvider].
final sessionByIdProvider = Provider.family<Session?, String>((ref, sessionId) {
  final sessions = ref.watch(sessionListProvider).asData?.value;
  if (sessions == null) return null;
  for (final s in sessions) {
    if (s.id == sessionId) return s;
  }
  return null;
});

class SessionListNotifier extends AsyncNotifier<List<Session>> {
  static const _uuid = Uuid();

  SessionRepository get _repo => ref.read(sessionRepositoryProvider);
  FairTeamGenerator get _generator => ref.read(fairTeamGeneratorProvider);

  @override
  Future<List<Session>> build() async {
    return _repo.loadAllSessions();
  }

  Future<Session> createSession({
    required String name,
    required DateTime date,
    String? description,
  }) async {
    final now = DateTime.now();
    final trimmedDesc = description?.trim();
    final session = Session(
      id: _uuid.v4(),
      name: name.trim(),
      date: date,
      description: (trimmedDesc == null || trimmedDesc.isEmpty)
          ? null
          : trimmedDesc,
      createdAt: now,
      updatedAt: now,
    );
    await _saveAndSync(session);
    return session;
  }

  Future<void> deleteSession(String sessionId) async {
    await _repo.deleteSession(sessionId);
    final current = state.asData?.value ?? const <Session>[];
    state = AsyncData(current.where((s) => s.id != sessionId).toList());
  }

  Future<void> addPlayer(String sessionId, String rawName) async {
    final session = _findSession(sessionId);
    if (session == null) return;
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) return;

    final resolvedName = _resolveDuplicateName(trimmed, session.players);
    final player = Player(
      id: _uuid.v4(),
      name: resolvedName,
      joinedAt: DateTime.now(),
    );

    await _saveAndSync(
      session.copyWith(
        players: [...session.players, player],
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<int> addPlayersBulk(
    String sessionId,
    List<String> rawNames, {
    bool autoSuffixDuplicates = true,
  }) async {
    final session = _findSession(sessionId);
    if (session == null) return 0;

    final currentPlayers = List<Player>.from(session.players);
    final now = DateTime.now();
    var addedCount = 0;

    for (final raw in rawNames) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;

      final exists = currentPlayers.any(
        (p) => p.name.toLowerCase() == trimmed.toLowerCase(),
      );

      if (exists && !autoSuffixDuplicates) {
        continue;
      }

      final resolvedName = exists
          ? _resolveDuplicateName(trimmed, currentPlayers)
          : trimmed;

      currentPlayers.add(
        Player(
          id: _uuid.v4(),
          name: resolvedName,
          joinedAt: now,
        ),
      );
      addedCount++;
    }

    if (addedCount > 0) {
      await _saveAndSync(
        session.copyWith(
          players: currentPlayers,
          updatedAt: DateTime.now(),
        ),
      );
    }
    return addedCount;
  }

  Future<void> renamePlayer(
    String sessionId,
    String playerId,
    String newName,
  ) async {
    final session = _findSession(sessionId);
    if (session == null) return;
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final updatedPlayers = session.players
        .map((p) => p.id == playerId ? p.copyWith(name: trimmed) : p)
        .toList();

    await _saveAndSync(
      session.copyWith(players: updatedPlayers, updatedAt: DateTime.now()),
    );
  }

  Future<void> togglePlayerActive(String sessionId, String playerId) async {
    final session = _findSession(sessionId);
    if (session == null) return;

    final updatedPlayers = session.players
        .map((p) => p.id == playerId ? p.copyWith(isActive: !p.isActive) : p)
        .toList();

    await _saveAndSync(
      session.copyWith(players: updatedPlayers, updatedAt: DateTime.now()),
    );
  }

  Future<void> removePlayer(String sessionId, String playerId) async {
    final session = _findSession(sessionId);
    if (session == null) return;

    final updatedPlayers =
        session.players.where((p) => p.id != playerId).toList();

    await _saveAndSync(
      session.copyWith(players: updatedPlayers, updatedAt: DateTime.now()),
    );
  }

  Future<void> updateSettings(
    String sessionId,
    GenerationSettings settings,
  ) async {
    final session = _findSession(sessionId);
    if (session == null) return;

    await _saveAndSync(
      session.copyWith(settings: settings, updatedAt: DateTime.now()),
    );
  }

  Future<Round> generateNextRound(String sessionId) async {
    final session = _findSession(sessionId);
    if (session == null) {
      throw StateError('Session not found');
    }

    final counts = StatsCalculator.computeAppearanceCounts(session.rounds);
    final nextNumber =
        session.rounds.isEmpty ? 1 : session.rounds.last.roundNumber + 1;

    final newRound = _generator.generateRound(
      activePlayers: session.activePlayers,
      appearanceCounts: counts,
      settings: session.settings,
      nextRoundNumber: nextNumber,
    );

    await _saveAndSync(
      session.copyWith(
        rounds: [...session.rounds, newRound],
        updatedAt: DateTime.now(),
      ),
    );
    return newRound;
  }

  Future<Round> regenerateLatestRound(String sessionId) async {
    final session = _findSession(sessionId);
    if (session == null || session.rounds.isEmpty) {
      return generateNextRound(sessionId);
    }

    final previousRounds = session.rounds.sublist(0, session.rounds.length - 1);
    final counts = StatsCalculator.computeAppearanceCounts(previousRounds);
    final roundNumber = session.rounds.last.roundNumber;

    final regenerated = _generator.generateRound(
      activePlayers: session.activePlayers,
      appearanceCounts: counts,
      settings: session.settings,
      nextRoundNumber: roundNumber,
    );

    await _saveAndSync(
      session.copyWith(
        rounds: [...previousRounds, regenerated],
        updatedAt: DateTime.now(),
      ),
    );
    return regenerated;
  }

  Future<void> undoLatestRound(String sessionId) async {
    final session = _findSession(sessionId);
    if (session == null || session.rounds.isEmpty) return;

    final updatedRounds = session.rounds.sublist(0, session.rounds.length - 1);
    await _saveAndSync(
      session.copyWith(rounds: updatedRounds, updatedAt: DateTime.now()),
    );
  }

  Future<void> deleteRound(String sessionId, String roundId) async {
    final session = _findSession(sessionId);
    if (session == null) return;

    final remaining = session.rounds.where((r) => r.id != roundId).toList();
    // Re-number rounds sequentially to keep history clean.
    final renumbered = [
      for (var i = 0; i < remaining.length; i++)
        remaining[i].copyWith(roundNumber: i + 1),
    ];

    await _saveAndSync(
      session.copyWith(rounds: renumbered, updatedAt: DateTime.now()),
    );
  }

  Session? _findSession(String sessionId) {
    final list = state.asData?.value;
    if (list == null) return null;
    for (final s in list) {
      if (s.id == sessionId) return s;
    }
    return null;
  }

  Future<void> _saveAndSync(Session session) async {
    await _repo.saveSession(session);
    final current = List<Session>.from(state.asData?.value ?? const []);
    final index = current.indexWhere((s) => s.id == session.id);
    if (index >= 0) {
      current[index] = session;
    } else {
      current.insert(0, session);
    }
    current.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    state = AsyncData(current);
  }

  String _resolveDuplicateName(String baseName, List<Player> existing) {
    final lowerExisting = existing.map((p) => p.name.toLowerCase()).toSet();
    if (!lowerExisting.contains(baseName.toLowerCase())) {
      return baseName;
    }
    var suffix = 2;
    while (lowerExisting.contains('$baseName ($suffix)'.toLowerCase())) {
      suffix++;
    }
    return '$baseName ($suffix)';
  }
}
