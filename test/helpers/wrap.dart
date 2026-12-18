import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/app/theme/theme.dart';
import 'package:rasikh/l10n/app_localizations.dart';

import '../data/test_db.dart';

/// Pumps [child] in a localized, themed app on an in-memory database.
Future<ProviderContainer> pumpWrapped(
  WidgetTester tester,
  Widget child, {
  ProviderContainer? container,
  Locale locale = const Locale('ar'),
}) async {
  final c = container ?? testContainer();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: buildTheme(
          Brightness.light,
          arabic: locale.languageCode == 'ar',
        ),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  await tester.pump();
  return c;
}
