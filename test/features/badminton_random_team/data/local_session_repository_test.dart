import 'package:btool/core/storage/key_value_storage.dart';
import 'package:btool/features/badminton_random_team/data/local_session_repository.dart';
import 'package:btool/features/badminton_random_team/domain/models/player.dart';
import 'package:btool/features/badminton_random_team/domain/models/session.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryStorage implements KeyValueStorage {
  final Map<String, String> _data = {};

  @override
  Future<String?> getString(String key) async => _data[key];

  @override
  Future<void> setString(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _data.remove(key);
  }
}

void main() {
  group('LocalSessionRepository', () {
    test('saves, loads, updates, and deletes sessions', () async {
      final repo = LocalSessionRepository(_InMemoryStorage());
      final now = DateTime(2027, 1, 1);

      final session = Session(
        id: 's1',
        name: 'Badminton Friday',
        date: now,
        createdAt: now,
        updatedAt: now,
        players: [Player(id: 'p1', name: 'An', joinedAt: now)],
      );

      await repo.saveSession(session);
      final loaded = await repo.loadAllSessions();
      expect(loaded.length, 1);
      expect(loaded.first.name, 'Badminton Friday');
      expect(loaded.first.players.length, 1);

      final updated = session.copyWith(name: 'Badminton Sunday');
      await repo.saveSession(updated);
      final fetched = await repo.getSessionById('s1');
      expect(fetched?.name, 'Badminton Sunday');

      await repo.deleteSession('s1');
      expect(await repo.loadAllSessions(), isEmpty);
    });
  });
}
