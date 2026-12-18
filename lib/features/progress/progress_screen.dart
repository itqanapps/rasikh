import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The Progress tab. Placeholder until the screen is built.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabProgress)),
      body: Center(child: Text(l10n.placeholderProgress)),
    );
  }
}
