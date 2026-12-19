import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/clock.dart';
import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/providers.dart';
import '../../../data/settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/reminder_settings.dart';

/// A calm note shown when the system dropped the scheduled reminders, with
/// a link to the "Reminder not arriving?" help. Dismissing it (or opening
/// the help) hides it.
class ReminderWipedNote extends ConsumerWidget {
  const ReminderWipedNote({super.key});

  Future<void> _dismiss(WidgetRef ref) async {
    final settings = ref.read(settingsProvider.notifier);
    await settings.set(
      SettingKeys.reminderNoteDismissedAt,
      ref.read(clockProvider)(),
    );
    await settings.reset(SettingKeys.reminderWipedAt);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(
      settingsProvider.select((s) => s.reminderWipedAt != null),
    );
    if (!shown) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final text = Color.lerp(c.primary, c.ink, 0.35);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 4),
        decoration: BoxDecoration(
          color: c.primarySoft,
          borderRadius: BorderRadius.circular(AppRadii.cardSmall),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 10, end: 8),
                  child: Icon(
                    Icons.notifications_paused_outlined,
                    size: 20,
                    color: text,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l10n.reminderWipedNote,
                      style: TextStyle(fontSize: 14, height: 1.6, color: text),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: Icon(Icons.close, size: 18, color: c.muted),
                  onPressed: () => _dismiss(ref),
                ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () {
                  _dismiss(ref);
                  showReminderHelp(context, ref);
                },
                child: Text(l10n.reminderWipedAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
