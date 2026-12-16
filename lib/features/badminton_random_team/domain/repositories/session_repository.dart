import '../models/session.dart';

/// Persistence contract for badminton sessions.
abstract interface class SessionRepository {
  Future<List<Session>> loadAllSessions();
  Future<Session?> getSessionById(String id);
  Future<void> saveSession(Session session);
  Future<void> deleteSession(String id);
}
