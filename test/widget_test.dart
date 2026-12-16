import 'package:btool/app/app.dart';
import 'package:btool/core/storage/key_value_storage.dart';
import 'package:btool/features/badminton_random_team/application/session_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStorage implements KeyValueStorage {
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
  testWidgets('BTool end-to-end session creation and team generation flow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final storage = _FakeStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          keyValueStorageProvider.overrideWithValue(storage),
        ],
        child: const BToolApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Home screen renders BTool branding and Badminton Tools.
    expect(find.text('BTool'), findsOneWidget);
    expect(find.text('Random Team Generator'), findsOneWidget);

    // 2. Navigate to Session Creation.
    await tester.tap(find.text('Tạo buổi đánh mới'));
    await tester.pumpAndSettle();
    expect(find.text('Tạo buổi đánh mới'), findsOneWidget);

    // 3. Submit session form.
    await tester.tap(find.text('Tạo buổi & Thêm người chơi'));
    await tester.pumpAndSettle();

    // 4. Add 5 players individually.
    final input = find.byType(TextField).first;
    for (final name in ['An', 'Binh', 'Chi', 'Dung', 'Em']) {
      await tester.enterText(input, name);
      await tester.tap(find.text('Thêm'));
      await tester.pumpAndSettle();
    }

    expect(find.text('5/5 đang chơi'), findsOneWidget);
    expect(find.text('5 người → 1 đội hoàn chỉnh, 1 người dư'), findsOneWidget);

    // 5. Generate Round 1.
    await tester.tap(find.text('Generate Teams (Lượt 1)'));
    await tester.pumpAndSettle();

    expect(find.text('Round #1'), findsOneWidget);
    expect(find.text('Team 1'), findsOneWidget);
    expect(
      find.text('Nghỉ lượt này (ưu tiên tuyệt đối ở lượt sau)'),
      findsOneWidget,
    );
  });

  testWidgets('BTool renders cleanly on mobile viewport without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          keyValueStorageProvider.overrideWithValue(_FakeStorage()),
        ],
        child: const BToolApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('BTool'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Toggle Dark Mode from Home screen.
    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
