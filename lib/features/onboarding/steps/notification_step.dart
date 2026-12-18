import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../onboarding_controller.dart';
import '../widgets/onboarding_page.dart';

/// Step 6: the daily reminder (stored now; scheduling comes later).
class NotificationStep extends ConsumerWidget {
  const NotificationStep({
    super.key,
    required this.onFinish,
    required this.busy,
  });

  final VoidCallback onFinish;

  /// Whether the answers are being saved.
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                onChanged: controller.setNotifications,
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
      ],
      footer: [
        OnboardingButton(
          label: l10n.onboardingFinish,
          onPressed: busy ? null : onFinish,
        ),
      ],
    );
  }
}
