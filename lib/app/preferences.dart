import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../shared/format/digits.dart';

/// The UI locale, from the stored language setting (Arabic by default).
final localeProvider = Provider<Locale>(
  (ref) => Locale(ref.watch(settingsProvider.select((s) => s.language)).name),
);

/// Light, dark or follow the system (default), from settings.
final themeModeProvider = Provider<ThemeMode>(
  (ref) => ref.watch(settingsProvider.select((s) => s.themeMode)),
);

/// How numbers are displayed (Arabic-Indic by default), from settings.
final digitStyleProvider = Provider<DigitStyle>(
  (ref) => ref.watch(settingsProvider.select((s) => s.digits)),
);
