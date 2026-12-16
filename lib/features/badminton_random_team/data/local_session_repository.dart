import 'dart:convert';

import '../../../../core/storage/key_value_storage.dart';
import '../domain/models/session.dart';
import '../domain/repositories/session_repository.dart';

/// Local JSON persistence for [Session] entities using [KeyValueStorage].
class LocalSessionRepository implements SessionRepository {
  LocalSessionRepository(this._storage);

  static const String _storageKey = 'btool_badminton_sessions_v1';

  final KeyValueStorage _storage;

  @override
  Future<List<Session>> loadAllSessions() async {
    final raw = await _storage.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    final sessions = decoded
        .map((e) => Session.fromJson(e as Map<String, dynamic>))
        .toList();

    sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sessions;
  }

  @override
  Future<Session?> getSessionById(String id) async {
    final sessions = await loadAllSessions();
    for (final session in sessions) {
      if (session.id == id) return session;
    }
    return null;
  }

  @override
  Future<void> saveSession(Session session) async {
    final sessions = List<Session>.from(await loadAllSessions());
    final index = sessions.indexWhere((s) => s.id == session.id);
    if (index >= 0) {
      sessions[index] = session;
    } else {
      sessions.insert(0, session);
    }
    await _persistAll(sessions);
  }

  @override
  Future<void> deleteSession(String id) async {
    final sessions = List<Session>.from(await loadAllSessions())
      ..removeWhere((s) => s.id == id);
    await _persistAll(sessions);
  }

  Future<void> _persistAll(List<Session> sessions) async {
    final encoded = jsonEncode(sessions.map((s) => s.toJson()).toList());
    await _storage.setString(_storageKey, encoded);
  }
}
