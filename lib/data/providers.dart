import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasikh_core/rasikh_core.dart';

import 'database.dart';
import 'events_repository.dart';
import 'plan_repository.dart';
import 'settings.dart';
import 'settings_repository.dart';

/// The open database. Overridden in `main` (and with an in-memory database
/// in tests).
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// Settings loaded before the first frame, so the UI starts with the stored
/// locale and theme. Overridden in `main`.
final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

final eventsRepositoryProvider = Provider(
  (ref) => EventsRepository(ref.watch(databaseProvider)),
);

final planRepositoryProvider = Provider(
  (ref) => PlanRepository(ref.watch(databaseProvider)),
);

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

/// The event log in order.
final eventsProvider = StreamProvider<List<Event>>(
  (ref) => ref.watch(eventsRepositoryProvider).watchAll(),
);

/// Whether the event log leaves the whole Quran memorized; false while the
/// log is loading.
final wholeQuranMemorizedProvider = Provider<bool>(
  (ref) => wholeQuranMemorized(ref.watch(eventsProvider).value ?? const []),
);

/// The active plan, or null before one is set up.
final activePlanProvider = StreamProvider<Plan?>(
  (ref) => ref.watch(planRepositoryProvider).watchActive(),
);

/// The current settings. Read with `ref.watch(settingsProvider)`, change with
/// `ref.read(settingsProvider.notifier).set(SettingKeys.x, value)`.
final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final subscription = ref
        .watch(settingsRepositoryProvider)
        .watch()
        .listen((settings) => state = settings);
    ref.onDispose(subscription.cancel);
    return ref.read(initialSettingsProvider);
  }

  /// Stores [value] for [setting]. The state follows once the database
  /// reports the change, so it always matches what is stored.
  Future<void> set<T>(Setting<T> setting, T value) =>
      ref.read(settingsRepositoryProvider).set(setting, value);

  /// Switches the UI language and sets that language's default digit
  /// style. Choosing the current language changes nothing, so a digit style
  /// picked by the user is kept.
  Future<void> setLanguage(AppLanguage language) async {
    if (language == state.language) return;
    await ref.read(settingsRepositoryProvider).setLanguage(language);
  }

  /// Removes the stored value of [setting], restoring its default.
  Future<void> reset(Setting<Object?> setting) =>
      ref.read(settingsRepositoryProvider).reset(setting);
}
