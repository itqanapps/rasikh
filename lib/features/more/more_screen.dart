import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The More tab. Placeholder until the screen is built.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabMore)),
      body: Center(child: Text(l10n.placeholderMore)),
    );
  }
}
