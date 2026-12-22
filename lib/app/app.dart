import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/widgets/widget_launch.dart';
import '../features/widgets/widget_sync.dart';
import '../l10n/app_localizations.dart';
import '../services/reminder_sync.dart';
import 'preferences.dart';
import 'router.dart';
import 'theme/theme.dart';

/// Root widget: theme, localization (RTL follows the locale) and routing.
class RasikhApp extends ConsumerWidget {
  const RasikhApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final arabic = locale.languageCode == 'ar';
    ref.watch(reminderSyncProvider);
    ref.watch(widgetSyncProvider);
    ref.watch(widgetLaunchProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildTheme(Brightness.light, arabic: arabic),
      darkTheme: buildTheme(Brightness.dark, arabic: arabic),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
