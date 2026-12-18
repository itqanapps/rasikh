import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/l10n/app_localizations.dart';
import 'package:rasikh/shared/widgets/section_header.dart';

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('ar'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('shows title and subtitle, no info button without info', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const SectionHeader(title: 'القواعد', subtitle: 'ما تراجعه ومتى')),
    );
    expect(find.text('القواعد'), findsOneWidget);
    expect(find.text('ما تراجعه ومتى'), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('info button toggles the explanation', (tester) async {
    await tester.pumpWidget(
      _wrap(const SectionHeader(title: 'القواعد', info: 'شرح القواعد')),
    );
    expect(find.text('شرح القواعد'), findsNothing);
    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(find.text('شرح القواعد'), findsOneWidget);
    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(find.text('شرح القواعد'), findsNothing);
  });
}
