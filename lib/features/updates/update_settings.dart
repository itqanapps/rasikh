import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart' show LocalDate;

import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../services/updates/update_controller.dart';
import '../../services/updates/update_source.dart';
import '../../shared/format/formatters.dart';
import '../../shared/widgets/list_card.dart';
import 'update_sheet.dart';

/// The Updates settings section: prompts on or off, a manual check and the
/// skipped version. Only shown in builds with an update source.
class UpdateSettings extends ConsumerStatefulWidget {
  const UpdateSettings({super.key});

  @override
  ConsumerState<UpdateSettings> createState() => _UpdateSettingsState();
}

class _UpdateSettingsState extends ConsumerState<UpdateSettings> {
  var _checking = false;

  Future<void> _checkNow() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _checking = true);
    final result = await ref.read(updateControllerProvider).checkNow();
    if (!mounted) return;
    setState(() => _checking = false);
    final info = result.info;
    if (result.status == UpdateCheckStatus.available && info != null) {
      await showUpdateSheet(context, info);
      return;
    }
    final text = switch (result.status) {
      UpdateCheckStatus.upToDate => l10n.updatesUpToDate,
      UpdateCheckStatus.signInRequired => l10n.updatesSignInNeeded,
      UpdateCheckStatus.unavailable => l10n.updatesUnavailable,
      _ => l10n.updatesCheckFailed,
    };
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final controller = ref.read(updateControllerProvider);
    final lastCheck = s.updateLastCheck;
    final skipped = s.updateSkipped;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListHeading(l10n.updatesTitle),
        ListCard(
          children: [
            ListRow(
              title: l10n.updatesPrompts,
              chevron: false,
              onTap: () => controller.setPrompts(!s.updatePrompts),
              trailing: Switch(
                value: s.updatePrompts,
                onChanged: controller.setPrompts,
              ),
            ),
            ListRow(
              title: _checking ? l10n.updatesChecking : l10n.updatesCheckNow,
              subtitle: lastCheck == null
                  ? null
                  : l10n.updatesLastCheck(
                      ref
                          .dateFormatter(context)
                          .short(LocalDate.fromDateTime(lastCheck.toLocal())),
                    ),
              onTap: _checking ? null : _checkNow,
            ),
            if (skipped != null)
              ListRow(
                title: l10n.updatesSkipped(skipped.split('+').first),
                trailing: TextButton(
                  onPressed: controller.unskip,
                  child: Text(l10n.updatesShowSkipped),
                ),
              ),
          ],
        ),
        ListNote(l10n.updatesNote),
      ],
    );
  }
}
