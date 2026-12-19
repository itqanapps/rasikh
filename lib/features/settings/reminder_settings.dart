import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/lifecycle.dart';
import '../../data/providers.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../services/diagnostics/log_error.dart';
import '../../services/notifications.dart';
import '../../shared/format/formatters.dart';
import '../../shared/widgets/app_sheet.dart';
import '../../shared/widgets/list_card.dart';

/// The daily reminder: on/off, time, a test notification and hints when
/// something may keep reminders from arriving. Turning it on asks the
/// system for permission; if that is denied it stays off.
class ReminderSettings extends ConsumerWidget {
  const ReminderSettings({super.key});

  Future<void> _setEnabled(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    final settings = ref.read(settingsProvider.notifier);
    if (!enabled) {
      await settings.set(SettingKeys.notificationsEnabled, false);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final denied = AppLocalizations.of(context).notifyPermissionDenied;
    final answer = await guarded<bool?>(
      'settings.permission',
      ref.read(reminderServiceProvider).requestPermission(),
      timeout: const Duration(seconds: 45),
      fallback: null,
    );
    ref.invalidate(notificationsAllowedProvider);
    ref.invalidate(reminderDeliveryProvider);
    await settings.set(SettingKeys.notificationsEnabled, answer != false);
    if (answer == false) {
      messenger.showSnackBar(SnackBar(content: Text(denied)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    // Read again when the user comes back from the system settings.
    ref.listen(appResumeProvider, (_, _) {
      ref.invalidate(notificationsAllowedProvider);
      ref.invalidate(reminderDeliveryProvider);
    });
    final on = s.notificationsEnabled;
    final delivery = on ? ref.watch(reminderDeliveryProvider).value : null;
    final failed = on && ref.watch(reminderFailedProvider);
    final service = ref.read(reminderServiceProvider);

    final Widget note;
    if (delivery != null && !delivery.allowed) {
      note = _NoteWithAction(
        text: l10n.notifyBlocked,
        action: l10n.notifyOpenSettings,
        onPressed: service.openNotificationSettings,
      );
    } else if (failed) {
      note = ListNote(l10n.notifyScheduleFailed);
    } else if (delivery != null && delivery.backgroundRestricted) {
      note = _NoteWithAction(
        text: l10n.notifyBackgroundRestricted,
        action: l10n.notifyOpenAppSettings,
        onPressed: service.openAppSettings,
      );
    } else {
      note = ListNote(l10n.settingsReminderNote);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListHeading(l10n.notifyTitle),
        ListCard(
          children: [
            ListRow(
              title: l10n.notifyEnabled,
              chevron: false,
              onTap: () => _setEnabled(context, ref, !on),
              trailing: Switch(
                value: on,
                onChanged: (v) => _setEnabled(context, ref, v),
              ),
            ),
            if (on) ...[
              ListRow(
                title: l10n.notifyTime,
                value: ref.time(s.notificationTime),
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: s.notificationTime,
                  );
                  if (time != null) {
                    await ref
                        .read(settingsProvider.notifier)
                        .set(SettingKeys.notificationTime, time);
                  }
                },
              ),
              ListRow(
                title: l10n.notifyTest,
                subtitle: l10n.notifyTestHint,
                onTap: () => sendTestNotification(context, ref),
              ),
              ListRow(
                title: l10n.notifyHelpTitle,
                onTap: () => showReminderHelp(context, ref),
              ),
            ],
          ],
        ),
        note,
      ],
    );
  }
}

/// Shows a test notification now and schedules another one a minute later.
Future<void> sendTestNotification(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final service = ref.read(reminderServiceProvider);
  final sent = await service.sendTest(
    TestNotification(
      title: l10n.notifyTestTitle,
      body: l10n.notifyTestBody,
      laterBody: l10n.notifyTestLaterBody,
      channelName: l10n.notifyTitle,
      channelDescription: l10n.reminderChannelDescription,
    ),
  );
  ref.invalidate(reminderDeliveryProvider);
  messenger.showSnackBar(
    SnackBar(content: Text(sent ? l10n.notifyTestSent : l10n.notifyTestFailed)),
  );
}

/// Explains what keeps reminders from arriving on some phones, with links
/// to the system settings.
Future<void> showReminderHelp(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final service = ref.read(reminderServiceProvider);
  return showAppSheet<void>(
    context,
    builder: (context) => SheetScaffold(
      title: l10n.notifyHelpTitle,
      subtitle: Text(l10n.notifyHelpBody),
      actions: [
        FilledButton(
          onPressed: service.openAppSettings,
          child: Text(l10n.notifyOpenAppSettings),
        ),
        OutlinedButton(
          onPressed: service.openNotificationSettings,
          child: Text(l10n.notifyOpenSettings),
        ),
      ],
    ),
  );
}

class _NoteWithAction extends StatelessWidget {
  const _NoteWithAction({
    required this.text,
    required this.action,
    required this.onPressed,
  });

  final String text;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: ListNote(text)),
        TextButton(onPressed: onPressed, child: Text(action)),
      ],
    );
  }
}
