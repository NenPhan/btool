import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/storage/key_value_storage.dart';
import 'features/badminton_random_team/application/session_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        keyValueStorageProvider.overrideWithValue(
          SharedPreferencesStorage(prefs),
        ),
      ],
      child: const BToolApp(),
    ),
  );
}
