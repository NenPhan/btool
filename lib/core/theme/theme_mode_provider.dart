import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/badminton_random_team/application/session_providers.dart';

const String _themeModeStorageKey = 'btool_theme_mode_v1';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Manages and persists the app's [ThemeMode] across all screens.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    Future.microtask(_loadSavedMode);
    return ThemeMode.light;
  }

  Future<void> _loadSavedMode() async {
    try {
      final storage = ref.read(keyValueStorageProvider);
      final saved = await storage.getString(_themeModeStorageKey);
      if (saved == 'dark') {
        state = ThemeMode.dark;
      } else if (saved == 'light') {
        state = ThemeMode.light;
      }
    } catch (_) {
      // Ignore storage errors and keep default light mode.
    }
  }

  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = next;
    try {
      final storage = ref.read(keyValueStorageProvider);
      await storage.setString(
        _themeModeStorageKey,
        next == ThemeMode.dark ? 'dark' : 'light',
      );
    } catch (_) {
      // Ignore storage errors so UI toggle still works immediately.
    }
  }
}
