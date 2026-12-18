import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The Plan tab. Placeholder until the screen is built.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabPlan)),
      body: Center(child: Text(l10n.placeholderPlan)),
    );
  }
}
