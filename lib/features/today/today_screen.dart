import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The Today tab. Placeholder until the screen is built.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabToday)),
      body: Center(child: Text(l10n.placeholderToday)),
    );
  }
}
