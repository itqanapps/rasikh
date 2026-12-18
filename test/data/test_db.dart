import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/data/database.dart';
import 'package:rasikh/data/providers.dart';
import 'package:rasikh/data/settings.dart';

/// A fresh in-memory database, closed at the end of the test.
///
/// Streams close synchronously so widget tests (fake async) can close it.
AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  return db;
}

/// A provider container on [db] (default: a fresh in-memory database),
/// optionally starting from [initial] settings.
ProviderContainer testContainer({AppDatabase? db, AppSettings? initial}) {
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db ?? memoryDatabase()),
      if (initial != null) initialSettingsProvider.overrideWithValue(initial),
    ],
  );
  addTearDown(container.dispose);
  return container;
}
