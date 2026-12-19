import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/diagnostics/log_error.dart';
import '../../../services/notifications.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/widgets/list_card.dart';
import '../onboarding_controller.dart';
import '../widgets/onboarding_page.dart';

/// Step 6: the daily reminder. Turning it on asks the system for permission;
/// if that is denied the reminder stays off.
class NotificationStep extends ConsumerStatefulWidget {
  const NotificationStep({
    super.key,
    required this.onFinish,
    required this.busy,
  });

  final VoidCallback onFinish;

  /// Whether the answers are being saved.
  final bool busy;

  @override
  ConsumerState<NotificationStep> createState() => _NotificationStepState();
}

class _NotificationStepState extends ConsumerState<NotificationStep> {
  bool _denied = false;

  Future<void> _toggle(bool enabled) async {
    final controller = ref.read(onboardingProvider.notifier);
    if (!enabled) {
      controller.setNotifications(false);
      return;
    }
    // Without a clear answer the switch turns on; Finish asks again.
    final answer = await guarded<bool?>(
      'setup.permission',
      ref.read(reminderServiceProvider).requestPermission(),
      timeout: OnboardingController.permissionTimeout,
      fallback: null,
    );
    if (!mounted) return;
    controller.setNotifications(answer != false);
    setState(() => _denied = answer == false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(onboardingProvider);
    final controller = ref.read(onboardingProvider.notifier);
    final c = context.colors;

    return OnboardingPage(
      title: l10n.notifyTitle,
      subtitle: l10n.notifySubtitle,
      body: [
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: Text(l10n.notifyEnabled),
                value: draft.notificationsEnabled,
                onChanged: _toggle,
              ),
              Divider(color: c.line, height: 1),
              ListTile(
                enabled: draft.notificationsEnabled,
                title: Text(l10n.notifyTime),
                trailing: Text(
                  ref.time(draft.notificationTime),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: draft.notificationTime,
                  );
                  if (picked != null) controller.setNotificationTime(picked);
                },
              ),
            ],
          ),
        ),
        if (_denied)
          ListNote(l10n.notifyPermissionDenied)
        else if (draft.notificationsEnabled)
          ListNote(l10n.notifyPermissionWhy),
      ],
      footer: [
        OnboardingButton(
          label: l10n.onboardingFinish,
          onPressed: widget.busy ? null : widget.onFinish,
        ),
      ],
    );
  }
}
