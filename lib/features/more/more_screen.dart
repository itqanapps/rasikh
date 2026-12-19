import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_info.dart';
import '../../app/router.dart';
import '../../app/theme/typography.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/list_card.dart';
import '../about/about_screen.dart';
import '../backup/backup_actions.dart';
import '../feedback/feedback_screen.dart';
import '../history/history_screen.dart';
import '../progress/stats_screen.dart';
import '../settings/reminder_settings.dart';
import '../settings/settings_sections.dart';
import '../tour/tour_controller.dart';
import '../updates/update_settings.dart';
import '../../services/updates/update_source.dart';

/// The More tab: history and stats, settings, data export and import, and
/// about.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 24),
          children: [
            Text(l10n.tabMore, style: AppTextStyles.screenTitle(context)),
            const SizedBox(height: 12),
            ListCard(
              children: [
                ListRow(
                  title: l10n.historyTitle,
                  onTap: () => openHistory(context),
                ),
                ListRow(
                  title: l10n.statsTitle,
                  onTap: () => openStats(context),
                ),
              ],
            ),
            settingsGap,
            const DisplaySettings(),
            settingsGap,
            const DateSettings(),
            settingsGap,
            const MemorizationSettings(),
            settingsGap,
            const ReminderSettings(),
            settingsGap,
            if (ref.watch(updateSourceProvider).isAvailable) ...[
              const UpdateSettings(),
              settingsGap,
            ],
            ListHeading(l10n.dataTitle),
            ListCard(
              children: [
                ListRow(
                  title: l10n.exportJson,
                  onTap: () => exportData(context, ref),
                ),
                ListRow(
                  title: l10n.importJson,
                  subtitle: l10n.importJsonHint,
                  onTap: () => importData(context, ref),
                ),
              ],
            ),
            ListNote(l10n.dataNote),
            settingsGap,
            ListCard(
              children: [
                ListRow(
                  title: l10n.tourReplay,
                  onTap: () {
                    context.go(AppRoutes.today);
                    ref.read(tourProvider.notifier).start();
                  },
                ),
                ListRow(
                  title: l10n.feedbackTitle,
                  onTap: () => openFeedback(context),
                ),
                ListRow(
                  title: l10n.aboutTitle,
                  value: appVersion,
                  onTap: () => openAbout(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
