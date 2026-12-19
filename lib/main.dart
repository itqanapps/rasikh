import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'data/database.dart';
import 'data/providers.dart';
import 'data/settings_repository.dart';
import 'features/about/about_screen.dart';
import 'services/notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerAssetLicenses();
  // Open the database and read settings before the first frame so the app
  // starts in the stored locale and theme.
  final db = AppDatabase.open();
  final settings = await SettingsRepository(db).load();
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings),
        if (Platform.isAndroid)
          reminderServiceProvider.overrideWithValue(
            LocalNotificationsReminders(),
          ),
      ],
      child: const RasikhApp(),
    ),
  );
}
